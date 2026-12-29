//! Gives the variables and parameters inside functions short names.
//!
//! Functions, classes and parameter properties keep their names, which programs can read, and so does
//! everything that `eval` or `with` can reach.
const std = @import("std");
const ast = @import("ast");
const scope_walker = @import("scope_walker.zig");
const NodeId = ast.NodeId;

const FIRST = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_$";
const REST = FIRST ++ "0123456789";

pub fn renameLocals(arena: *ast.Arena, alloc: std.mem.Allocator, program_id: NodeId) !void {
    var backing = std.heap.ArenaAllocator.init(alloc);
    defer backing.deinit();
    var renamer = Renamer{ .arena = arena, .alloc = backing.allocator() };

    for (arena.get(program_id).program.body) |stmt| switch (arena.get(stmt).*) {
        .import_decl => |i| for (i.specifiers) |s| try renamer.keep(arena.get(s.local).ident.name),
        else => {},
    };
    const walker = scope_walker.ScopeWalker(Renamer){ .arena = arena, .handler = &renamer };
    try walker.visit(program_id);
    // `\u0061` and `a` are one variable, and nobody writes the first.
    if (renamer.has_escaped_names) return;
    try renamer.chooseNames();
    try renamer.expandShorthands();
    for (renamer.uses.items) |use| {
        const name = renamer.symbols.items[use.symbol].new_name orelse continue;
        arena.getMut(use.node).ident.name = try alloc.dupe(u8, renamer.names.items[name]);
    }
}

const Scope = struct {
    kind: scope_walker.ScopeKind,
    parent: ?u32,
    /// Its own variables.
    symbols: std.ArrayListUnmanaged(u32) = .empty,
    /// Variables of enclosing scopes that are used in this scope or in one inside.
    captured: std.ArrayListUnmanaged(u32) = .empty,
    /// `eval` or `with` can look names up here.
    is_dynamic: bool = false,
};

const Symbol = struct {
    name: []const u8,
    scope: u32,
    /// The symbol of an enclosing scope that this one hides.
    hides: ?u32,
    is_kept: bool = false,
    /// Index in `Renamer.names`.
    new_name: ?u32 = null,
};

const Renamer = struct {
    arena: *ast.Arena,
    alloc: std.mem.Allocator,
    scopes: std.ArrayListUnmanaged(Scope) = .empty,
    symbols: std.ArrayListUnmanaged(Symbol) = .empty,
    uses: std.ArrayListUnmanaged(struct { node: NodeId, symbol: u32 }) = .empty,
    current: ?u32 = null,
    /// The symbol each name stands for in the current scope.
    visible: std.StringHashMapUnmanaged(u32) = .empty,
    /// Pairs of scope and symbol that are in `Scope.captured`.
    captures: std.AutoHashMapUnmanaged([2]u32, void) = .empty,
    /// Names that something which is not renamed has.
    kept: std.StringHashMapUnmanaged(void) = .empty,
    /// Short names, shortest first.
    names: std.ArrayListUnmanaged([]const u8) = .empty,
    next_name: usize = 0,
    has_escaped_names: bool = false,

    fn keep(self: *Renamer, name: []const u8) !void {
        try self.kept.put(self.alloc, name, {});
    }

    fn nameOf(self: *Renamer, id: NodeId) ?[]const u8 {
        return switch (self.arena.get(id).*) {
            .ident => |i| {
                if (std.mem.indexOfScalar(u8, i.name, '\\') != null) self.has_escaped_names = true;
                return i.name;
            },
            else => null,
        };
    }

    // ---- what the scope walker reports ----

    pub fn open(self: *Renamer, kind: scope_walker.ScopeKind, _: []const NodeId) !void {
        try self.scopes.append(self.alloc, .{ .kind = kind, .parent = self.current });
        self.current = @intCast(self.scopes.items.len - 1);
        if (kind == .with) self.markDynamic();
    }

    pub fn close(self: *Renamer) void {
        const scope = self.scopes.items[self.current.?];
        for (scope.symbols.items) |id| {
            const symbol = self.symbols.items[id];
            if (symbol.hides) |outer| {
                self.visible.getPtr(symbol.name).?.* = outer;
            } else _ = self.visible.remove(symbol.name);
        }
        self.current = scope.parent;
    }

    pub fn bind(self: *Renamer, id: NodeId) !void {
        const name = self.nameOf(id) orelse return;
        const scope = &self.scopes.items[self.current.?];
        const entry = try self.visible.getOrPut(self.alloc, name);
        if (entry.found_existing) {
            const owner = self.symbols.items[entry.value_ptr.*].scope;
            // `var` with the name of a parameter is the parameter.
            const is_same = owner == self.current.? or
                (scope.kind == .body and owner == scope.parent and self.scopes.items[owner].kind == .function);
            if (is_same) return;
        }
        const symbol: u32 = @intCast(self.symbols.items.len);
        try self.symbols.append(self.alloc, .{
            .name = name,
            .scope = self.current.?,
            .hides = if (entry.found_existing) entry.value_ptr.* else null,
            // Other files and scripts can use what is at the top.
            .is_kept = scope.parent == null,
        });
        try scope.symbols.append(self.alloc, symbol);
        entry.value_ptr.* = symbol;
    }

    pub fn declares(self: *Renamer, id: NodeId, declaration: scope_walker.Declaration) !void {
        const name = self.nameOf(id) orelse return;
        try self.references(id);
        const symbol = self.visible.get(name) orelse return;
        switch (declaration) {
            .variable => {},
            .name => self.symbols.items[symbol].is_kept = true,
            // In `catch (e) { var e = 1 }` one name declares a variable and assigns another.
            .hoisted => {
                var next: ?u32 = symbol;
                while (next) |s| {
                    const kind = self.scopes.items[self.symbols.items[s].scope].kind;
                    if (kind == .body or kind == .function) break;
                    self.symbols.items[s].is_kept = true;
                    next = self.symbols.items[s].hides;
                }
                if (next) |s| if (s != symbol) {
                    self.symbols.items[s].is_kept = true;
                };
            },
        }
    }

    pub fn references(self: *Renamer, id: NodeId) !void {
        const name = self.nameOf(id) orelse return;
        const symbol = self.visible.get(name) orelse {
            if (std.mem.eql(u8, name, "eval")) self.markDynamic();
            return self.keep(name);
        };
        try self.uses.append(self.alloc, .{ .node = id, .symbol = symbol });
        const owner = self.symbols.items[symbol].scope;
        var scope = self.current.?;
        while (scope != owner) : (scope = self.scopes.items[scope].parent.?) {
            if ((try self.captures.getOrPut(self.alloc, .{ scope, symbol })).found_existing) break;
            try self.scopes.items[scope].captured.append(self.alloc, symbol);
        }
    }

    fn markDynamic(self: *Renamer) void {
        var next = self.current;
        while (next) |scope| : (next = self.scopes.items[scope].parent) self.scopes.items[scope].is_dynamic = true;
    }

    // ---- choosing names ----

    fn chooseNames(self: *Renamer) !void {
        for (self.symbols.items) |*symbol| {
            if (self.scopes.items[symbol.scope].is_dynamic) symbol.is_kept = true;
            if (symbol.is_kept) try self.keep(symbol.name);
        }
        // For each name, the last scope that cannot use it for its own variables.
        var taken_in: std.ArrayListUnmanaged(u32) = .empty;
        // Scopes are in source order, so the names of enclosing ones are known.
        for (self.scopes.items, 0..) |scope, index| {
            const mark: u32 = @intCast(index + 1);
            for (scope.captured.items) |symbol| self.take(taken_in.items, symbol, mark);
            // `let` in a body cannot have the name of a parameter.
            if (scope.parent) |parent| switch (self.scopes.items[parent].kind) {
                .function, .catch_clause => for (self.scopes.items[parent].symbols.items) |symbol| self.take(taken_in.items, symbol, mark),
                else => {},
            };
            var name: u32 = 0;
            for (scope.symbols.items) |symbol| {
                if (self.symbols.items[symbol].is_kept) continue;
                while (true) : (name += 1) {
                    if (name == taken_in.items.len) {
                        try taken_in.append(self.alloc, 0);
                        try self.names.append(self.alloc, try self.nextName());
                    }
                    if (taken_in.items[name] != mark) break;
                }
                self.symbols.items[symbol].new_name = name;
                name += 1;
            }
        }
    }

    fn take(self: *Renamer, taken_in: []u32, symbol: u32, mark: u32) void {
        if (self.symbols.items[symbol].new_name) |name| taken_in[name] = mark;
    }

    fn nextName(self: *Renamer) ![]const u8 {
        while (true) {
            var rest = self.next_name;
            self.next_name += 1;
            var buffer: [16]u8 = undefined;
            buffer[0] = FIRST[rest % FIRST.len];
            rest /= FIRST.len;
            var len: usize = 1;
            while (rest > 0) : (len += 1) {
                rest -= 1;
                buffer[len] = REST[rest % REST.len];
                rest /= REST.len;
            }
            const name = buffer[0..len];
            if (!isReserved(name) and !self.kept.contains(name)) return self.alloc.dupe(u8, name);
        }
    }

    // ---- applying them ----

    /// `{ name }` becomes `{ name: name }` where the variable gets another name.
    fn expandShorthands(self: *Renamer) !void {
        var renamed = try std.DynamicBitSetUnmanaged.initEmpty(self.alloc, self.arena.nodes.items.len);
        for (self.uses.items) |use| {
            if (self.symbols.items[use.symbol].new_name != null) renamed.set(use.node);
        }
        for (0..self.arena.nodes.items.len) |id| switch (self.arena.get(@intCast(id)).*) {
            .object_expr => |o| for (o.props) |*prop| {
                if (prop.* != .shorthand) continue;
                const value = prop.shorthand;
                const variable = switch (self.arena.get(value).*) {
                    // `({ name = 1 } = value)`
                    .assign_expr => |a| a.left,
                    .assign_pat => |a| a.left,
                    else => value,
                };
                if (!renamed.isSet(variable)) continue;
                const span = self.arena.get(variable).span();
                prop.* = .{ .kv = .{ .key = try self.copyOf(variable), .value = value, .computed = false, .span = span } };
            },
            .object_pat => |p| for (p.props) |*prop| {
                if (prop.* != .assign or prop.assign.computed or !renamed.isSet(prop.assign.key)) continue;
                const key = prop.assign.key;
                prop.assign.key = try self.copyOf(key);
                if (prop.assign.value == null) prop.assign.value = key;
            },
            else => {},
        };
    }

    fn copyOf(self: *Renamer, id: NodeId) !NodeId {
        return self.arena.push(self.arena.get(id).*);
    }
};

fn isReserved(name: []const u8) bool {
    const words = [_][]const u8{ "as", "do", "if", "in", "is", "of", "for", "let", "new", "try", "var", "case", "else", "enum", "eval", "null", "this", "true", "void", "with" };
    for (words) |word| if (std.mem.eql(u8, word, name)) return true;
    return false;
}
