module Admin
  # Sample ticket PDFs previewed on the settings page.
  class TicketDesignsController < BaseController
    def show
      authorize Setting
      return head :not_found unless TicketDesigns.key?(params[:key])

      send_data TicketPdfGenerator.sample(params[:key]),
        type: "application/pdf", disposition: "inline", filename: "sample-ticket-#{params[:key]}.pdf"
    end
  end
end
