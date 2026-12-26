
pub const napi_env__ = opaque {};
pub const napi_env = ?*napi_env__;
pub const napi_value__ = opaque {};
pub const napi_value = ?*napi_value__;
pub const napi_callback_info__ = opaque {};
pub const napi_callback_info = ?*napi_callback_info__;
pub const napi_deferred__ = opaque {};
pub const napi_deferred = ?*napi_deferred__;
pub const napi_async_work__ = opaque {};
pub const napi_async_work = ?*napi_async_work__;

pub const napi_status = enum(c_int) {
    napi_ok = 0,
    napi_invalid_arg = 1,
    napi_object_expected = 2,
    napi_string_expected = 3,
    napi_name_expected = 4,
    napi_function_expected = 5,
    napi_number_expected = 6,
    napi_boolean_expected = 7,
    napi_array_expected = 8,
    napi_generic_failure = 9,
    napi_pending_exception = 10,
    napi_cancelled = 11,
    napi_escape_called_without_handle_scope = 12,
    napi_would_block = 13,
    napi_async_work_rejected = 14,
    napi_async_work_cancelled = 15,
    napi_invalid_handle_scope = 16,
    _,
};

pub const napi_valuetype = enum(c_int) {
    napi_undefined = 0,
    napi_null = 1,
    napi_boolean = 2,
    napi_number = 3,
    napi_string = 4,
    napi_symbol = 5,
    napi_object = 6,
    napi_function = 7,
    napi_external = 8,
    napi_bigint = 9,
    _,
};

pub const napi_ok: napi_status = .napi_ok;
pub const napi_undefined: napi_valuetype = .napi_undefined;
pub const napi_null: napi_valuetype = .napi_null;
pub const napi_string: napi_valuetype = .napi_string;
pub const napi_object: napi_valuetype = .napi_object;
pub const napi_function: napi_valuetype = .napi_function;
pub const napi_boolean: napi_valuetype = .napi_boolean;

pub const napi_callback = *const fn (napi_env, napi_callback_info) callconv(.c) napi_value;
pub const napi_async_execute_callback = *const fn (napi_env, ?*anyopaque) callconv(.c) void;
pub const napi_async_complete_callback = *const fn (napi_env, napi_status, ?*anyopaque) callconv(.c) void;

pub const NAPI_AUTO_LENGTH: usize = std.math.maxInt(usize);

const std = @import("std");

pub extern fn napi_get_cb_info(env: napi_env, cbinfo: napi_callback_info, argc: *usize, argv: [*c]napi_value, this_arg: *napi_value, data: ?*?*anyopaque) napi_status;
pub extern fn napi_typeof(env: napi_env, value: napi_value, result: *napi_valuetype) napi_status;
pub extern fn napi_get_value_bool(env: napi_env, value: napi_value, result: *bool) napi_status;
pub extern fn napi_get_boolean(env: napi_env, value: bool, result: *napi_value) napi_status;
pub extern fn napi_get_value_string_utf8(env: napi_env, value: napi_value, buf: [*c]u8, bufsize: usize, result: *usize) napi_status;
pub extern fn napi_create_string_utf8(env: napi_env, str: [*c]const u8, length: usize, result: *napi_value) napi_status;
pub extern fn napi_create_object(env: napi_env, result: *napi_value) napi_status;
pub extern fn napi_create_array_with_length(env: napi_env, length: usize, result: *napi_value) napi_status;
pub extern fn napi_create_uint32(env: napi_env, value: u32, result: *napi_value) napi_status;
pub extern fn napi_create_function(env: napi_env, utf8name: [*c]const u8, length: usize, cb: napi_callback, data: ?*anyopaque, result: *napi_value) napi_status;
pub extern fn napi_get_null(env: napi_env, result: *napi_value) napi_status;
pub extern fn napi_get_named_property(env: napi_env, object: napi_value, utf8name: [*c]const u8, result: *napi_value) napi_status;
pub extern fn napi_set_named_property(env: napi_env, object: napi_value, utf8name: [*c]const u8, value: napi_value) napi_status;
pub extern fn napi_get_property_names(env: napi_env, object: napi_value, result: *napi_value) napi_status;
pub extern fn napi_get_array_length(env: napi_env, value: napi_value, result: *u32) napi_status;
pub extern fn napi_get_element(env: napi_env, object: napi_value, index: u32, result: *napi_value) napi_status;
pub extern fn napi_is_array(env: napi_env, value: napi_value, result: *bool) napi_status;
pub extern fn napi_set_element(env: napi_env, object: napi_value, index: u32, value: napi_value) napi_status;
pub extern fn napi_throw_error(env: napi_env, code: [*c]const u8, msg: [*c]const u8) napi_status;
pub extern fn napi_create_promise(env: napi_env, deferred: *napi_deferred, promise: *napi_value) napi_status;
pub extern fn napi_resolve_deferred(env: napi_env, deferred: napi_deferred, resolution: napi_value) napi_status;
pub extern fn napi_reject_deferred(env: napi_env, deferred: napi_deferred, rejection: napi_value) napi_status;
pub extern fn napi_create_error(env: napi_env, code: napi_value, msg: napi_value, result: *napi_value) napi_status;
pub extern fn napi_create_async_work(env: napi_env, async_resource: napi_value, resource_name: napi_value, execute: napi_async_execute_callback, complete: napi_async_complete_callback, data: ?*anyopaque, result: *napi_async_work) napi_status;
pub extern fn napi_queue_async_work(env: napi_env, work: napi_async_work) napi_status;
pub extern fn napi_delete_async_work(env: napi_env, work: napi_async_work) napi_status;
