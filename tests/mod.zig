//! Test root. Every test file must be referenced here (Zig only runs tests
//! in files reachable from this root via `@import`).
const std = @import("std");

test {
    // unit: parser
    _ = @import("unit/parser/parser_test.zig");
    _ = @import("unit/parser/ts_syntax_test.zig");
    _ = @import("unit/parser/jsx_parser_test.zig");
    _ = @import("unit/parser/js_syntax_test.zig");
    // unit: core
    _ = @import("unit/core/cache_test.zig");
    _ = @import("unit/core/checker_test.zig");
    _ = @import("unit/core/compile_test.zig");
    _ = @import("unit/core/diagnostics_test.zig");
    _ = @import("unit/core/fast_strip_test.zig");
    // unit: resolver
    _ = @import("unit/resolver/aliases_test.zig");
    _ = @import("unit/resolver/paths_test.zig");
    _ = @import("unit/resolver/paths_fs_test.zig");
    _ = @import("unit/resolver/tsconfig_paths_test.zig");
    // unit: transform
    _ = @import("unit/transform/advanced_features_test.zig");
    _ = @import("unit/transform/class_names_test.zig");
    _ = @import("unit/transform/const_enum_test.zig");
    _ = @import("unit/transform/decorators_test.zig");
    _ = @import("unit/transform/define_test.zig");
    _ = @import("unit/transform/elide_imports_test.zig");
    _ = @import("unit/transform/interop_test.zig");
    _ = @import("unit/transform/jsx_test.zig");
    _ = @import("unit/transform/json5_test.zig");
    _ = @import("unit/transform/minify_test.zig");
    _ = @import("unit/transform/module_interop_test.zig");
    _ = @import("unit/transform/output_options_test.zig");
    _ = @import("unit/transform/pipeline_test.zig");
    _ = @import("unit/transform/react_compiler_test.zig");
    _ = @import("unit/transform/strip_types_test.zig");
    // shared helpers
    _ = @import("util.zig");
}
