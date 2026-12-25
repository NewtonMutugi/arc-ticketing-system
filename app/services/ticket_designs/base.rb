module TicketDesigns
  # Draws one attendee's ticket on the current page of a Prawn document.
  # Subclasses implement #draw and .description; every design shares the same page size.
  class Base
    # 8.5 x 2.5 inches in PDF points (72 dpi)
    PAGE_WIDTH = 612
    PAGE_HEIGHT = 180

    ASSETS = Rails.root.join("lib/assets/ticket")
    MIN_FONT_SIZE = 7

    def self.title
      name.demodulize.titleize
    end

    def self.description
      raise NotImplementedError
    end

    # Embedded TTFs rather than the built-in Helvetica, which raises on characters
    # outside Windows-1252 (e.g. the "ũ" in "Wanjirũ").
    def self.register_fonts(pdf)
      fonts = ASSETS.join("fonts")
      pdf.font_families.update(
        "Oswald" => { normal: fonts.join("Oswald-Regular.ttf").to_s },
        "Sans" => {
          normal: fonts.join("LiberationSans-Regular.ttf").to_s,
          bold: fonts.join("LiberationSans-Bold.ttf").to_s
        }
      )
    end

    def initialize(pdf, order:, event:)
      @pdf = pdf
      @order = order
      @event = event
    end

    def draw(attendee)
      raise NotImplementedError
    end

    private

    attr_reader :pdf, :order, :event

    def draw_background(path)
      pdf.image ASSETS.join(path).to_s, width: PAGE_WIDTH, height: PAGE_HEIGHT, at: [ 0, PAGE_HEIGHT ]
    end

    def full_name(attendee)
      "#{attendee.first_name} #{attendee.last_name}"
    end

    # Generates: https://tickets.rubyconf.africa/admin/verify/TOKEN123
    def verification_url(attendee)
      options = Rails.application.config.action_mailer.default_url_options
      host = options[:host] || "tickets.rubyconf.africa"
      protocol = options[:protocol] || "https"
      "#{protocol}://#{host}/admin/verify/#{attendee.token}"
    end

    # Draws a single line with its baseline at `at`, shrinking it to fit `width` and
    # cutting it with an ellipsis once it would become too small to read.
    # Returns the width of the drawn text.
    def line(text, at:, size:, width:, font: "Sans", style: :normal, align: :left)
      text = text.to_s.squish
      drawn_width = 0
      pdf.font(font, style: style) do
        natural = pdf.width_of(text, size: size)
        size = [ size * width / natural, MIN_FONT_SIZE ].max if natural > width

        if pdf.width_of(text, size: size) > width + 0.01
          text = text.chop while text.present? && pdf.width_of("#{text}…", size: size) > width
          text = "#{text.rstrip}…"
        end

        x, y = at
        drawn_width = pdf.width_of(text, size: size)
        x -= drawn_width / 2 if align == :center
        pdf.draw_text text, at: [ x, y ], size: size
      end
      drawn_width
    end
  end
end
