ActiveAdmin.register Order do
  permit_params :status

  filter :id
  filter :customer_name
  filter :email
  filter :status
  filter :payment_status
  filter :created_at

  index do
    selectable_column
    id_column
    column :customer_name
    column :email
    column :total do |order|
      number_to_currency(order.total)
    end
    column :status
    column :payment_status
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :id
      row :customer_name
      row :email
      row :address
      row :city
      row :province
      row :postal_code
      row(:subtotal) { |o| number_to_currency(o.subtotal) }
      row(:tax) { |o| number_to_currency(o.tax) }
      row(:tax_rate) { |o| number_to_percentage(o.tax_rate.to_d * 100, precision: 3) }
      row(:total) { |o| number_to_currency(o.total) }
      row :status
      row :payment_status
      row :stripe_session_id
      row :stripe_payment_intent_id
      row :created_at
    end

    panel "Ordered Products" do
      table_for order.order_items do
        column("Product") { |item| item.product&.name || "Product unavailable" }
        column :quantity
        column("Saved Unit Price") { |item| number_to_currency(item.unit_price) }
        column("Line Total") { |item| number_to_currency(item.quantity * item.unit_price) }
      end
    end
  end

  form do |f|
    f.inputs "Order Fulfilment Status" do
      f.input :status, as: :select,
              collection: %w[pending processing shipped completed cancelled]
    end
    f.actions
  end
end
