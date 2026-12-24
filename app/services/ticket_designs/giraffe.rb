module TicketDesigns
  # The artwork already holds the logo, the perforation and the ruby in the middle
  # of the QR code, so the coordinates below are tied to it.
  class Giraffe < Base
    INK = "000000"
    PAPER = "FFFFFF"

    LEFT = 18.2

    # QR code: centred on the ruby in the artwork
    QR_CENTER_X = 544.05
    QR_CENTER_Y = 104.2
    QR_SIZE = 100
    QR_LOGO_SIZE = 27.5
    FINDER_MODULES = 7

    def self.description
      "Cream with painted giraffes and a ruby in the QR code."
    end

    def draw(attendee)
      draw_background("giraffe/background.jpg")

      pdf.fill_color INK
      label("ATTENDEE", at: [ LEFT, 104.7 ])
      value(full_name(attendee), at: [ LEFT, 76.8 ], size: 23, width: 320)

      label("TICKET TYPE", at: [ LEFT, 42.5 ])
      type_width = value(attendee.ticket.title, at: [ 78.4, 43.5 ], size: 13, width: 145)

      # The date moves right to make room for a long ticket type
      date_left = [ 153, 78.4 + type_width + 10 ].max
      label("DATE", at: [ date_left, 42.5 ])
      value(event.start_date.strftime("%b %-d, %Y"), at: [ date_left + 30, 43.5 ], size: 13, width: 100)

      line(event.location, at: [ LEFT, 15.3 ], size: 13, width: 350, font: "Oswald")

      draw_qr_code(attendee)

      pdf.fill_color PAPER
      line(attendee.token, at: [ QR_CENTER_X, 24.5 ], size: 9, width: 106, align: :center)
    end

    private

    def label(text, at:)
      line(text, at: at, size: 9.5, width: 60, font: "Oswald")
    end

    def value(text, at:, size:, width:)
      line(text, at: at, size: size, width: width, style: :bold)
    end

    # White round modules on the black stub. Error correction is at its highest level
    # because the ruby hides the modules in the middle.
    def draw_qr_code(attendee)
      modules = RQRCode::QRCode.new(verification_url(attendee), level: :h).modules
      count = modules.size
      unit = QR_SIZE / count.to_f
      left = QR_CENTER_X - QR_SIZE / 2.0
      top = QR_CENTER_Y + QR_SIZE / 2.0

      pdf.fill_color PAPER
      modules.each_with_index do |row, y|
        row.each_with_index do |dark, x|
          next if !dark || finder?(x, y, count) || behind_logo?(x, y, count, unit)

          pdf.circle [ left + (x + 0.5) * unit, top - (y + 0.5) * unit ], unit / 2
        end
      end
      pdf.fill

      far = count - FINDER_MODULES
      [ [ 0, 0 ], [ far, 0 ], [ 0, far ] ].each do |x, y|
        center = [ left + (x + 3.5) * unit, top - (y + 3.5) * unit ]
        [ [ PAPER, 3.5 ], [ INK, 2.5 ], [ PAPER, 1.5 ] ].each do |color, radius|
          pdf.fill_color color
          pdf.fill_circle center, radius * unit
        end
      end
    end

    def finder?(x, y, count)
      far = count - FINDER_MODULES
      (x < FINDER_MODULES && (y < FINDER_MODULES || y >= far)) || (x >= far && y < FINDER_MODULES)
    end

    def behind_logo?(x, y, count, unit)
      [ x, y ].all? { |i| ((i + 0.5 - count / 2.0) * unit).abs < QR_LOGO_SIZE / 2.0 }
    end
  end
end
