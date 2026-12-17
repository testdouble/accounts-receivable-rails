require "rails_helper"

RSpec.describe "Invoices", type: :request do
  let(:client_name) { "GotHub" }
  let(:service_name) { "Consulting Services" }
  let(:service) { create(:service, name: service_name) }
  let(:client) { create(:client, name: client_name) }
  let(:invoice) { create(:invoice, client: client, line_items: [build(:line_item, service: service)]) }

  describe "get /invoices" do
    subject { get invoices_path }

    it "renders index" do
      create(:invoice, client: client, line_items: [build(:line_item, service: service)])
      create(:invoice, client: client, line_items: [build(:line_item, service: service)])

      subject

      expect(response).to render_template(:index)
      expect(response.body).to include(client_name)
      expect(response.body).to include(client_name)
    end
  end

  describe "get /invoices/:id" do
    subject { get invoice_path(invoice) }

    it "renders show" do
      subject

      expect(response).to render_template(:show)
      expect(response.body).to include(client_name)
      expect(response.body).to include(service_name)
    end
  end

  describe "get /invoices/:id with currency" do
    it "shows amounts in yen using the converted rate" do
      allow(CurrencyConverter).to receive(:yen_rate).and_return(150.0)

      get invoice_path(invoice, currency: "JPY")

      expect(response.body).to include("Show in $")
      expect(response.body).to include("Rate: 1 USD = 150¥")
      expect(response.body).not_to include("$0.")
    end

    it "falls back to USD when the rate service is down" do
      allow(CurrencyConverter).to receive(:yen_rate).and_raise(CurrencyConverter::Error, "down")

      get invoice_path(invoice, currency: "JPY")

      expect(response.body).to include("Show in ¥")
      expect(response.body).to include("Yen rate is unavailable right now")
    end

    it "shows the USD fallback banner when the rate feed is unreachable" do
      allow_any_instance_of(Net::HTTP).to receive(:get).and_raise(SocketError, "down")

      get invoice_path(invoice, currency: "JPY")

      expect(response.body).to include("Yen rate is unavailable right now")
      expect(response.body).to include("Show in ¥")
      expect(response.body).not_to include("Rate: 1 USD")
      expect(response.body).to match(/\$\d/)
    end

    it "converts price overrides and the total to yen" do
      allow(CurrencyConverter).to receive(:yen_rate).and_return(150.0)
      priced = create(:service, name: "Priced work", price_cents: 8000)
      invoice = create(:invoice, client: client, line_items: [build(:line_item, service: priced, quantity: 2, price_override_cents: 5000)])

      get invoice_path(invoice, currency: "JPY")

      # override 5000 cents -> 7500 yen per unit; 2 units -> 15000 yen subtotal and total
      expect(response.body).to include("7500¥")
      expect(response.body.scan("15000¥").size).to be >= 2
    end

    it "rounds each unit price to whole yen before multiplying by quantity" do
      allow(CurrencyConverter).to receive(:yen_rate).and_return(162.11)
      priced = create(:service, name: "Rounding work", price_cents: 4000)
      invoice = create(:invoice, client: client, line_items: [build(:line_item, service: priced, quantity: 40)])

      get invoice_path(invoice, currency: "JPY")

      # unit 6484.4 -> 6484 yen; subtotal and total are 6484 x 40 = 259360, not 259376
      expect(response.body).to include("6484¥")
      expect(response.body.scan("259360¥").size).to be >= 2
      expect(response.body).not_to include("259376¥")
    end

    it "shows USD by default with a toggle to yen" do
      get invoice_path(invoice)

      expect(response.body).to include("Show in ¥")
      expect(response.body).not_to include("Rate: 1 USD")
    end
  end

  describe "get /invoices/new" do
    subject { get new_invoice_path }

    it "renders new" do
      subject
      expect(response).to render_template(:new)
    end
  end

  describe "post /invoices" do
    let(:invoice_name) { "Brand New Invoice" }

    subject { post invoices_path, params: {invoice: {name: invoice_name, client_id: client.id}} }

    it "creates a new invoice" do
      subject

      expect(response).to redirect_to(assigns(:invoice))
      follow_redirect!
      expect(response.body).to include("Invoice was successfully created.")
      expect(Invoice.count).to be(1)
    end
  end

  describe "put /invoices/:id" do
    let!(:new_client) { create :client }

    subject { put invoice_path(invoice), params: {invoice: {client_id: new_client.id}} }

    it "updates the invoice" do
      subject

      expect(response).to redirect_to(assigns(:invoice))
      follow_redirect!
      expect(response.body).to include("Invoice was successfully updated.")
      expect(invoice.reload.client_id).to be(new_client.id)
    end
  end

  describe "delete /invoices/:id" do
    subject { delete invoice_path(invoice) }

    it "destroys the invoice" do
      subject

      expect(response).to redirect_to(invoices_path)
      follow_redirect!
      expect(response.body).to include("Invoice was successfully destroyed.")
    end
  end
end
