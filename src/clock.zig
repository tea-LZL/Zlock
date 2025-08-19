const std = @import("std");

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    const c = @cImport({
        @cInclude("SDL2/SDL.h");
        @cInclude("SDL2/SDL_ttf.h");
    });

    if (c.SDL_Init(c.SDL_INIT_VIDEO) != 0) {
        std.debug.print("SDL_Init Error: {s}\n", .{c.SDL_GetError()});
        return;
    }
    defer c.SDL_Quit();

    if (c.TTF_Init() != 0) {
        std.debug.print("TTF_Init Error: {s}\n", .{c.TTF_GetError()});
        return;
    }
    defer c.TTF_Quit();

    const window = c.SDL_CreateWindow("Zig Clock", c.SDL_WINDOWPOS_CENTERED, c.SDL_WINDOWPOS_CENTERED, 320, 120, c.SDL_WINDOW_SHOWN);
    if (window == null) {
        std.debug.print("SDL_CreateWindow Error: {s}\n", .{c.SDL_GetError()});
        return;
    }
    defer c.SDL_DestroyWindow(window);

    const renderer = c.SDL_CreateRenderer(window, -1, c.SDL_RENDERER_ACCELERATED);
    if (renderer == null) {
        std.debug.print("SDL_CreateRenderer Error: {s}\n", .{c.SDL_GetError()});
        return;
    }
    defer c.SDL_DestroyRenderer(renderer);

    const font_path = "DejaVuSans.ttf"; // Place a TTF font in your project directory
    const font = c.TTF_OpenFont(font_path, 48);
    if (font == null) {
        std.debug.print("TTF_OpenFont Error: {s}\n", .{c.TTF_GetError()});
        return;
    }
    defer c.TTF_CloseFont(font);

    var running: bool = true;
    var event: c.SDL_Event = undefined;
    while (running) {
        while (c.SDL_PollEvent(&event) != 0) {
            if (event.type == c.SDL_QUIT) running = false;
        }
        const now = std.time.timestamp();
        const sec = @mod(now, 60);
        const min = @mod(@divTrunc(now, 60), 60);
        const hour = @mod(@divTrunc(now, 3600), 24);
        var buf: [8]u8 = undefined;
        _ = std.fmt.bufPrint(&buf, "{0:0>2}:{1:0>2}:{2:0>2}", .{ hour, min, sec });

        var color = c.SDL_Color{ .r = 255, .g = 255, .b = 255, .a = 255 };
        const surface = c.TTF_RenderText_Solid(font, &buf, color);
        if (surface == null) {
            std.debug.print("TTF_RenderText Error: {s}\n", .{c.TTF_GetError()});
            break;
        }
        defer c.SDL_FreeSurface(surface);
        const texture = c.SDL_CreateTextureFromSurface(renderer, surface);
        if (texture == null) {
            std.debug.print("SDL_CreateTextureFromSurface Error: {s}\n", .{c.SDL_GetError()});
            break;
        }
        defer c.SDL_DestroyTexture(texture);

        _ = c.SDL_SetRenderDrawColor(renderer, 0, 0, 0, 255);
        _ = c.SDL_RenderClear(renderer);
        var dst_rect = c.SDL_Rect{ .x = 40, .y = 30, .w = surface.w, .h = surface.h };
        _ = c.SDL_RenderCopy(renderer, texture, null, &dst_rect);
        c.SDL_RenderPresent(renderer);
        std.time.sleep(1_000_000_000);
    }
}
