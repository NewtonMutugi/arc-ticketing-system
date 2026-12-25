require "prawn"
require "rqrcode"

# Renders one page per attendee, in the design chosen in Settings unless one is given.
class TicketPdfGenerator
  # A PDF with made-up details, for previewing a design. Nothing is saved, and the
  # token matches no attendee.
  def self.sample(design)
    event = Event.new(title: "RubyConf Africa", location: "Sarit Centre, Westlands", start_date: Date.new(2027, 5, 21))
    ticket = Ticket.new(title: "Full Pass", event: event)
    order = Order.new(order_no: "SAMPLE-ORDER")
    order.order_items.build(ticket: ticket)
    attendee = Attendee.new(first_name: "John", last_name: "Doe Smith", ticket: ticket, token: "SAMPLE00000000000000")

    new(order, [ attendee ], design: design).render
  end

  def initialize(order, attendees = nil, design: Setting.ticket_design)
    @order = order
    @event = order.order_items.first.ticket.event
    @attendees = attendees || order.attendees
    @design = TicketDesigns.fetch(design)
  end

  def render
    # Margin 0 is crucial for the full-bleed background
    Prawn::Document.new(page_size: [ @design::PAGE_WIDTH, @design::PAGE_HEIGHT ], margin: 0, compress: true) do |pdf|
      @design.register_fonts(pdf)
      design = @design.new(pdf, order: @order, event: @event)

      @attendees.each_with_index do |attendee, index|
        pdf.start_new_page if index > 0
        design.draw(attendee)
      end
    end.render
  end
end
