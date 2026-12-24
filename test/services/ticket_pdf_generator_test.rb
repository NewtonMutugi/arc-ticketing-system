require "test_helper"

class TicketPdfGeneratorTest < ActiveSupport::TestCase
  setup do
    @attendee = attendees(:one)
    @attendee.update!(first_name: "John", last_name: "Doe Smith", token: "7872BB1343A9FBE0C1D2")
    @order = @attendee.order
  end

  TicketDesigns.all.each_key do |design|
    test "#{design}: renders one 8.5 x 2.5 inch page per attendee" do
      pdf = render(design, [ @attendee, attendees(:two) ])

      assert_equal 2, pdf.scan(%r{/Type /Page\b(?!s)}).size
      assert_equal [ "0 0 612 180" ], pdf.scan(%r{/MediaBox \[([^\]]+)\]}).flatten.map { |box| box.split.map(&:to_i).join(" ") }.uniq
    end

    test "#{design}: renders names outside Windows-1252" do
      @attendee.update!(first_name: "Wanjirũ", last_name: "Mũthoni")

      assert_equal 1, page_count(render(design))
    end

    test "#{design}: keeps overlong and missing values on one page" do
      @attendee.ticket.update!(title: "Super Early Bird Full Conference Pass With Workshops")
      @attendee.event.update!(location: "A very long venue address, " * 12)
      @attendee.update!(first_name: "Maximiliana " * 8, last_name: nil, token: nil)

      assert_equal 1, page_count(render(design))
    end

    test "#{design}: renders a sample without saving anything" do
      assert_no_difference [ "Event.count", "Order.count", "Attendee.count" ] do
        assert_equal 1, page_count(TicketPdfGenerator.sample(design))
      end
    end
  end

  test "uses the design chosen in settings" do
    Setting.ticket_design = "elephant"
    assert_equal render("elephant").bytesize, TicketPdfGenerator.new(@order, [ @attendee ]).render.bytesize

    Setting.ticket_design = "giraffe"
    assert_equal render("giraffe").bytesize, TicketPdfGenerator.new(@order, [ @attendee ]).render.bytesize
  end

  test "falls back to the default when the stored design no longer exists" do
    Setting.ticket_design = "retired"

    assert_equal TicketDesigns::DEFAULT, Setting.ticket_design
  end

  private

  def render(design, attendees = [ @attendee ])
    TicketPdfGenerator.new(@order, attendees, design: design).render
  end

  def page_count(pdf)
    pdf.scan(%r{/Type /Page\b(?!s)}).size
  end
end
