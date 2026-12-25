require "stringio"

module TicketDesigns
  class Elephant < Base
    LABEL_COLOR = "D9A5A8"
    WHITE = "FFFFFF"
    BLACK = "000000"

    LEFT = 20
    STUB_LEFT = 442
    QR_SIZE = 100
    QR_LEFT = 476
    QR_TOP = 140

    def self.description
      "Maroon and gold with a line-art elephant. Shows the order reference."
    end

    def draw(attendee)
      draw_background("elephant/background.png")
      pdf.image Rails.root.join("public/ruby_conf_logo.png").to_s, width: 120, at: [ LEFT, 160 ]

      pdf.fill_color WHITE
      pdf.font("Helvetica", style: :italic) do
        pdf.text_box "Official Ticket", at: [ 340, 160 ], width: 90, size: 8, align: :right
      end

      field("Attendee", full_name(attendee), at: [ LEFT, 110 ], width: 290, size: 16, gap: 16.6)
      field("Order Ref", order.order_no, at: [ LEFT, 71.4 ], width: 130)
      field("Ticket Type", attendee.ticket.title, at: [ 160, 71.4 ], width: 92)
      field("Event Date", event.start_date.strftime("%b %d, %Y"), at: [ 260, 71.4 ], width: 100)
      field("Location", event.location, at: [ LEFT, 36.4 ], width: 300)

      draw_stub(attendee)
    end

    private

    def field(label, value, at:, width:, size: 10, gap: 12.2)
      x, y = at
      pdf.fill_color LABEL_COLOR
      line(label, at: at, size: 7, width: width, style: :bold)
      pdf.fill_color WHITE
      line(value.to_s.upcase, at: [ x, y - gap ], size: size, width: width, style: :bold)
    end

    def draw_stub(attendee)
      pdf.stroke_color WHITE
      pdf.line_width 1
      pdf.dash([ 4, 4 ])
      pdf.stroke_vertical_line(0, PAGE_HEIGHT, at: STUB_LEFT - 2)
      pdf.undash

      pdf.fill_color BLACK
      pdf.fill_rectangle [ STUB_LEFT, PAGE_HEIGHT ], PAGE_WIDTH - STUB_LEFT, PAGE_HEIGHT

      qr_png = RQRCode::QRCode.new(verification_url(attendee)).as_png(size: 170, border_modules: 0)
      pdf.image StringIO.new(qr_png.to_s), width: QR_SIZE, at: [ QR_LEFT, QR_TOP ]

      pdf.fill_color WHITE
      line(attendee.token, at: [ QR_LEFT + QR_SIZE / 2.0, 19.3 ], size: 8, width: 120, align: :center)
    end
  end
end
