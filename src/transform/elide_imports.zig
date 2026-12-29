const std = @import("std");
const ast = @import("parser").ast;
const bindings = @import("bindings.zig");
const scope_walker = @import("scope_walker.zig");
const Declaration = scope_walker.Declaration;
const NodeId = ast.NodeId;
const ScopeKind = scope_walker.ScopeKind;

/// Marks imports that are never used as a value as type-only or `declare`, so `stripTypes` removes them.
pub fn elideTypeOnlyImports(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    const root = arena.get(program_id);
    if (root.* != .program) return;

    var finder = Finder{ .arena = arena, .alloc = alloc };
    defer finder.imports.deinit(alloc);
    defer finder.shadows.deinit(alloc);
    defer finder.hidden.deinit(alloc);
    defer finder.scopes.deinit(alloc);
    defer finder.aliases.deinit(alloc);
    for (root.program.body) |stmt| switch (arena.get(stmt).*) {
        .import_decl => |i| for (i.specifiers) |s| {
            const name = finder.identName(s.local);
            if (name.len > 0) try finder.imports.put(alloc, name, .{});
        },
        else => {},
    };
    for (arena.nodes.items, 0..) |node, id| switch (node) {
        .var_decl => |v| if (v.is_import_alias) {
            try finder.aliases.append(alloc, @intCast(id));
            try finder.imports.put(alloc, finder.identName(v.declarators[0].id), .{});
        },
        else => {},
    };
    if (finder.imports.count() == 0) return;

    // A value declared next to an import of the same name can only mean the import is a type.
    const walker = finder.walker();
    try walker.visit(program_id);
    try finder.visitUsedAliases();

    for (arena.nodes.items) |node| switch (node) {
        .import_decl => |imp| {
            if (imp.is_type_only or imp.attributes.len > 0) continue;
            for (imp.specifiers) |*spec| {
                const import = finder.imports.get(finder.identName(spec.local)) orelse continue;
                if (!import.is_used) spec.is_type_only = true;
            }
        },
        else => {},
    };
}

const Import = struct {
    is_used: bool = false,
    /// How many enclosing scopes declare the same name, which then does not refer to the import.
    shadow_depth: u32 = 0,
};

const Finder = struct {
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    imports: std.StringHashMapUnmanaged(Import) = .empty,
    /// Shadowed names of the scopes being visited, innermost last.
    shadows: std.ArrayListUnmanaged([]const u8) = .empty,
    /// Shadow depths that aliases of the scopes being visited replaced.
    hidden: std.ArrayListUnmanaged(struct { name: []const u8, depth: u32 }) = .empty,
    /// How long the lists above were when each scope being visited was opened.
    scopes: std.ArrayListUnmanaged(struct { shadows: usize, hidden: usize }) = .empty,
    /// `import x = N.y` declarations that no value reference was found for yet.
    aliases: std.ArrayListUnmanaged(NodeId) = .empty,

    fn walker(self: *Finder) scope_walker.ScopeWalker(Finder) {
        return .{ .arena = self.arena, .handler = self };
    }

    fn identName(self: *Finder, id: NodeId) []const u8 {
        return switch (self.arena.get(id).*) {
            .ident => |i| i.name,
            else => "",
        };
    }

    /// What an alias refers to is only used when the alias is.
    fn visitUsedAliases(self: *Finder) !void {
        var i: usize = 0;
        while (i < self.aliases.items.len) {
            const decl = self.arena.get(self.aliases.items[i]).var_decl;
            if (!self.imports.get(self.identName(decl.declarators[0].id)).?.is_used) {
                i += 1;
                continue;
            }
            _ = self.aliases.swapRemove(i);
            if (decl.declarators[0].init) |target| try self.walker().visit(target);
            i = 0;
        }
        for (self.aliases.items) |id| self.arena.getMut(id).var_decl.is_declare = true;
    }

    pub fn open(self: *Finder, _: ScopeKind, statements: []const NodeId) !void {
        try self.scopes.append(self.alloc, .{ .shadows = self.shadows.items.len, .hidden = self.hidden.items.len });
        // An alias declared here hides what the enclosing scopes declare under its name.
        for (statements) |stmt| switch (self.arena.get(bindings.declarationOf(self.arena, stmt)).*) {
            .var_decl => |v| if (v.is_import_alias) {
                const name = self.identName(v.declarators[0].id);
                const import = self.imports.getPtr(name).?;
                try self.hidden.append(self.alloc, .{ .name = name, .depth = import.shadow_depth });
                import.shadow_depth = 0;
            },
            else => {},
        };
    }

    pub fn close(self: *Finder) void {
        const mark = self.scopes.pop().?;
        for (self.shadows.items[mark.shadows..]) |name| self.imports.getPtr(name).?.shadow_depth -= 1;
        self.shadows.shrinkRetainingCapacity(mark.shadows);
        while (self.hidden.items.len > mark.hidden) {
            const alias = self.hidden.pop().?;
            self.imports.getPtr(alias.name).?.shadow_depth = alias.depth;
        }
    }

    pub fn bind(self: *Finder, id: NodeId) !void {
        const name = self.identName(id);
        const import = self.imports.getPtr(name) orelse return;
        import.shadow_depth += 1;
        try self.shadows.append(self.alloc, name);
    }

    pub fn declares(_: *Finder, _: NodeId, _: Declaration) !void {}

    pub fn references(self: *Finder, id: NodeId) !void {
        const import = self.imports.getPtr(self.identName(id)) orelse return;
        if (import.shadow_depth == 0) import.is_used = true;
    }

    pub fn skips(self: *Finder, id: NodeId) bool {
        const node = self.arena.get(id).*;
        return node == .cond_expr and isDecoratorMetadataTypeFallback(self.arena, node.cond_expr);
    }
};

fn isDecoratorMetadataTypeFallback(arena: *ast.Arena, e: anytype) bool {
    if (!isIdentNamed(arena, e.consequent, "Object")) return false;

    const typeof_name = typeofUndefinedGuardName(arena, e.cond) orelse return false;
    const alternate_name = runtimeRootName(arena, e.alternate) orelse return false;

    return std.mem.eql(u8, typeof_name, alternate_name);
}

fn typeofUndefinedGuardName(arena: *ast.Arena, node_id: ast.NodeId) ?[]const u8 {
    return switch (arena.get(node_id).*) {
        .binary_expr => |b| blk: {
            if (b.op != .eq3) break :blk null;

            if (isUndefinedString(arena, b.right)) {
                break :blk typeofOperandName(arena, b.left);
            }

            if (isUndefinedString(arena, b.left)) {
                break :blk typeofOperandName(arena, b.right);
            }

            break :blk null;
        },
        else => null,
    };
}

fn typeofOperandName(arena: *ast.Arena, node_id: ast.NodeId) ?[]const u8 {
    return switch (arena.get(node_id).*) {
        .unary_expr => |u| blk: {
            if (u.op != .typeof) break :blk null;
            break :blk runtimeRootName(arena, u.argument);
        },
        else => null,
    };
}

fn runtimeRootName(arena: *ast.Arena, node_id: ast.NodeId) ?[]const u8 {
    return switch (arena.get(node_id).*) {
        .ident => |i| i.name,
        .member_expr => |m| runtimeRootName(arena, m.object),
        else => null,
    };
}

fn isIdentNamed(arena: *ast.Arena, node_id: ast.NodeId, name: []const u8) bool {
    return switch (arena.get(node_id).*) {
        .ident => |i| std.mem.eql(u8, i.name, name),
        else => false,
    };
}

fn isUndefinedString(arena: *ast.Arena, node_id: ast.NodeId) bool {
    return switch (arena.get(node_id).*) {
        .str_lit => |s| std.mem.eql(u8, s.value, "undefined"),
        else => false,
    };
}
