require 'lib/input'
def boot args
  args.state = {}
end
def tick args
  WHITE = {r: 255, g: 255, b: 255}
  BLACK = {r: 0, g: 0, b: 0}
  RED = {r: 200, g: 00, b: 0}
  # args.outputs.background_color = BLACK
  args.state.game_clock = Kernel.tick_count
  args.state.minutes ||= 50
  args.state.starting_amt = 3600
  args.state.countdown ||= args.state.minutes * 3600
  args.state.countdown -= 1
  unless args.state.input
    args.state.input, args.state.border = input_box args, x: 100, y: 600, w: 300, h: 25
  end
  # args.outputs.borders << {x: 100, y: 600, w: 300, h: 25}
  # args.state.input ||= Input::Text.new(x: 100, y: 600, w: 300, focussed: true,
  #                                      prompt_color: {**WHITE},
  #                                      text_color: {**BLACK})

  # p args.state.input
  args.outputs.borders << args.state.border
  args.state.input.tick
  args.state.input_value = args.state.input.value

  wth args, "input value #{args.state.input_value}"
  # puts args.state.border
  # args.outputs.watch "#{p(args.state.input)}"
  args.state.logo_rect ||= { x: 576,
                             y: 200,
                             w: 128,
                             h: 101,
                             dx: 5,
                             dy: 4}



  args.outputs.sprites << { x: args.state.logo_rect.x,
                            y: args.state.logo_rect.y,
                            w: args.state.logo_rect.w,
                            h: args.state.logo_rect.h,
                            path: 'dragonruby.png'}

  render_timer args
  progress = (args.state.countdown / (args.state.minutes * args.state.starting_amt))

  # putz progress
  args.outputs.primitives << progress_bar(:left, 640, 200, "Time Left", progress)
  args.outputs.primitives << args.state.input

unless args.state.countdown.zero?
  args.state.logo_rect.x += args.state.logo_rect.dx
  args.state.logo_rect.y += args.state.logo_rect.dy
end
  if args.state.logo_rect.x > 1280
    args.state.logo_rect.dx *= -1
  elsif args.state.logo_rect.x < 0
    args.state.logo_rect.dx *= -1
  end

  if args.state.logo_rect.y > 720
    args.state.logo_rect.dy *= -1
  elsif args.state.logo_rect.y < 0
    args.state.logo_rect.dy *= -1
  end
end

def render_timer(args)
  args.outputs.primitives << { x: args.grid.w/2,
                               y: 30.from_bottom,
                               #text: '%.0f' % args.state.game_clock.fdiv(60),
                               text: ' %d:%02d' % [args.state.countdown.idiv(60 * 60), (args.state.countdown.idiv(60) % 60)],
                               # text: ' %d:%02d' % [args.state.countdown.idiv(60*60), args.state.countdown.idiv(60)],
                               size_px: 40,
                               anchor_x: 0.5,
                               anchor_y: 0.5,
                               primitive_marker: :label}.merge(WHITE)
end

def progress_bar id, x, y, text, percentage
  rect = {
  id: id,
  text: text,
  primitives: [
      fill = {x: x, y: y, w: 300, h: 50, **RED, }.solid!, # sets definition for solid (which fills the bar with gray)
      label = {x: x + 10, y: y + 30, text: text, size_enum: 2, alignment_enum: 0, **WHITE}.label!, # sets definition for label, positions inside border
      border = {x: x, y: y, w: 300, h: 50, **WHITE, }.border!, # sets definition of border
  ]
  }

  rect.primitives[0].w = 300 * percentage
  rect.primitives
end
   $gtk.reset


def wth args, value
  $outputs.watch value
end


def input_box args, x:, y:, w:, h:

  some_border = {x: x, y: y, w: w, h: h, **BLACK}
  box = Input::Text.new(x: x, y: y, w: w, focussed: true,
                                       prompt_color: {**WHITE},
                                       text_color: {**BLACK})
  puts "returning border: #{some_border}, x: #{x}, #{w}"
  [box, some_border]
end
