module Admin
  class SettingsController < BaseController
    layout "dashboard"

    def show
      authorize Setting
      @mpesa_mode = Setting.mpesa_mode
      @mpesa_business_number = Setting.mpesa_business_number
      @session_timeout = Setting.session_timeout
      @ticket_design = Setting.ticket_design
      @users = User.all.order(created_at: :desc)
    end

    def update
      authorize Setting

      if params[:ticket_design].present? && !TicketDesigns.key?(params[:ticket_design])
        return redirect_to admin_settings_path, alert: "Unknown ticket design."
      end

      Setting.mpesa_mode = params[:mpesa_mode] if params[:mpesa_mode].present?
      Setting.mpesa_business_number = params[:mpesa_business_number] if params[:mpesa_business_number].present?
      Setting.session_timeout = params[:session_timeout] if params[:session_timeout].present?
      Setting.ticket_design = params[:ticket_design] if params[:ticket_design].present?

      redirect_to admin_settings_path, notice: "Settings updated successfully."
    end
  end
end
