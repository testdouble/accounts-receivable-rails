class InvoicesController < ApplicationController
  before_action :set_invoice, only: [:show, :edit, :update, :destroy]
  after_action :save_line_items, except: [:index]

  def index
    @invoices = Invoice.all
  end

  def show
    @client = @invoice.client

    @currency = params[:currency] == "JPY" ? "JPY" : "USD"
    @yen_rate = nil
    if @currency == "JPY"
      begin
        @yen_rate = CurrencyConverter.yen_rate
      rescue CurrencyConverter::Error
        @currency = "USD"
        @rate_notice = "Yen rate is unavailable right now, so amounts are shown in USD."
      end
    end

    @line_items = (
      @invoice.line_items.joins(:product).where("products.price_cents != 0") +
      @invoice.line_items.joins(:service).where("services.price_cents != 0")
    ).group_by { |line_item| line_item.service.present? ? :service : :product }

    lines = @line_items.values.flatten
    @total = lines.sum { |line_item| unit_price_cents(line_item) * line_item.quantity }
    @yen_total = @yen_rate && lines.sum { |line_item| CurrencyConverter.to_yen(unit_price_cents(line_item), @yen_rate) * line_item.quantity }
  end

  def new
    @invoice = Invoice.new
  end

  def edit
  end

  def create
    @invoice = Invoice.new(invoice_params)

    if @invoice.save
      redirect_to @invoice, notice: "Invoice was successfully created."
    else
      render :new
    end
  end

  def update
    if @invoice.update(invoice_params)
      redirect_to @invoice, notice: "Invoice was successfully updated."
    else
      render :edit
    end
  end

  def destroy
    @invoice.destroy
    redirect_to invoices_url, notice: "Invoice was successfully destroyed."
  end

  private

  def unit_price_cents(line_item)
    line_item.price_override_cents || line_item.product&.price_cents || line_item.service&.price_cents
  end

  def set_invoice
    @invoice = Invoice.find(params[:id])
  end

  def save_line_items
    return if @invoice.blank?
    @invoice.line_items.each(&:save)
  end

  def invoice_params
    params.require(:invoice).permit(:client_id, :net_days, :note)
  end
end
