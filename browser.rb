require "tk"

SCROLL_STEP = 100

class Browser
  WIDTH, HEIGHT = 800, 600
  HSTEP, VSTEP = 13, 18
  def initialize(title:)
    @window = TkRoot.new(title:)
    @canvas = TkCanvas.new(
      @window,
      width: WIDTH,
      height: HEIGHT
    )
    @canvas.pack

    # Initialize the scroll position
    @scroll = 0

    # Bind the Down arrow key to scrolldown
    @window.bind("Down") { scrolldown }

    # Bind the Up arrow key to scrollup
    @window.bind("Up") { scrollup }

    @window.bind("MouseWheel") { |e| scroll_by(-e.delta * 10) }
  end

  def load(url:)
    body = url.request
    text = lexer(body)

    @display_list = layout(text)
    draw
  end

  def lexer(body)
    text = ""
    in_tag = false # Whether we are inside a tag
    body.each_char do |c|
      if c == "<"
        in_tag = true
      elsif c == ">"
        in_tag = false
      elsif !in_tag
        text += c
      end
    end

    text
  end

  def layout(text)
    display_list = []
    cursor_x, cursor_y = HSTEP, VSTEP
    text.each_char do |c|
      # Start a new line on a newline character
      if c == "\n"
        cursor_x = HSTEP
        cursor_y += VSTEP * 1.5
        next
      end

      # Add the character and its position to the display list
      display_list.push([cursor_x, cursor_y, c])
      cursor_x += HSTEP
      if cursor_x >= WIDTH - HSTEP
        cursor_y += VSTEP
        cursor_x = HSTEP
      end
    end

    display_list
  end

  def draw
    @canvas.delete("all")
    @display_list.each do |x, y, c|
      # Skip characters below the bottom of the screen
      next if y > @scroll + HEIGHT

      # Skip characters above the top of the screen
      next if y + VSTEP < @scroll

      TkcText.new(@canvas, x, y - @scroll, text: c)
    end
  end

  def scrolldown
    @scroll += SCROLL_STEP
    draw
  end

  def scrollup
    @scroll = [@scroll - SCROLL_STEP, 0].max
    draw
  end

  def scroll_by(amount)
    @scroll = [@scroll + amount, 0].max
    draw
  end
end
