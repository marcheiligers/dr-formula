BACKGROUND = { r: 0x10, g: 0x10, b: 0x10 }.freeze
FOREGROUND = { r: 0x50, g: 0xFF, b: 0x50 }.freeze

# require_relative 'cube'
require_relative 'penger'

def clear(args)
  args.outputs.background_color = BACKGROUND
end

def point(args, p)
  s = 20
  args.outputs.solids << { x: p.x - s / 2, y: p.y - s / 2, w: s, h: s }.solid!(FOREGROUND)
end

def line(args, p1, p2)
  args.outputs.lines << { x: p1.x, y: p1.y, x2: p2.x, y2: p2.y }.line!(FOREGROUND)
end

def screen(p)
  # -1..1 => 0..2 => 0..1 => 0..w
  {
    # DRGTK is not square, so centering a 720p square
    x: (p.x + 1) / 2 * Grid.h + (Grid.w - Grid.h) / 2,
    # DRGTK has y = 0 at the bottom
    # y: (1 - (p.y + 1) / 2) * Grid.h
    y: (p.y + 1) / 2 * Grid.h
  }
end

def project(p)
  {
    x: p.x / p.z,
    y: p.y / p.z
  }
end

FPS = 60

def translate_z(p, dz)
  { x: p.x, y: p.y, z: p.z + dz }
end

def rotate_xz(p, angle)
  c = Math.cos(angle)
  s = Math.sin(angle)
  {
    x: p.x * c - p.z * s,
    y: p.y,
    z: p.x * s + p.z * c,
  }
end

def tick args
  if args.state.tick_count == 0
    args.state.dz = 1
    args.state.angle = 0
    args.state.dt = 1 / FPS
  end

  # dz += 1*dt;
  args.state.angle += Math::PI * args.state.dt
  clear(args)
  # for (const v of vs) {
  #     point(screen(project(translate_z(rotate_xz(v, angle), dz))))
  # }
  FS.each do |f|
    i = -1
    while (i += 1) < f.length
      a = VS[f[i]]
      b = VS[f[(i + 1) % f.length]]
      line(
        args,
        screen(project(translate_z(rotate_xz(a, args.state.angle), args.state.dz))),
        screen(project(translate_z(rotate_xz(b, args.state.angle), args.state.dz)))
      )
    end
  end

  args.outputs.primitives << GTK.framerate_diagnostics_primitives
end
