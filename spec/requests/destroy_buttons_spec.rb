require "rails_helper"

RSpec.describe "Destroy buttons", type: :request do
  let(:service) { create(:service) }
  let(:product) { create(:product) }
  let(:client) { create(:client) }
  let(:invoice) { create(:invoice, client: client, line_items: [build(:line_item, service: service)]) }

  [
    ["clients", :client],
    ["products", :product],
    ["services", :service],
    ["invoices", :invoice]
  ].each do |page, record_name|
    describe "/#{page}" do
      it "renders a DELETE form with a Turbo confirm" do
        record = send(record_name) # create the record before the index loads
        get "/#{page}"

        expect(response.body).to include(%(action="#{send("#{record_name}_path", record)}"))
        expect(response.body).to include(%(name="_method" value="delete"))
        expect(response.body).to include(%(data-turbo-confirm="Are you sure?"))
      end
    end
  end

  it "renders the line item destroy button with a Turbo confirm" do
    invoice
    get "/line_items"

    expect(response.body).to include(%(action="#{line_item_path(invoice.line_items.first)}"))
    expect(response.body).to include(%(data-turbo-confirm="Are you sure?"))
  end

  it "deletes a product when the destroy request is sent" do
    product
    expect { delete product_path(product) }.to change(Product, :count).by(-1)
    expect(response).to redirect_to(products_url)
  end

  it "deletes an invoice when the destroy request is sent" do
    invoice
    expect { delete invoice_path(invoice) }.to change(Invoice, :count).by(-1)
    expect(response).to redirect_to(invoices_url)
  end
end
