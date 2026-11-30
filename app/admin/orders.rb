
ActiveAdmin.register Order do
  permit_params :customer_id,
                :customer_name,
                :email,
                :address,
                :city,
                :province,
                :postal_code,
                :subtotal,
                :tax,
                :total,
                :tax_rate,
                :status,
                :payment_status

  index do
    selectable_column
    id_column
    column :customer_name
    column :email
    column :total
    column :status
    column :payment_status

    column :order_items do |order|
      order.order_items.count
    end

    column :created_at
    actions
  end

  filter :customer_name
  filter :email
  filter :status
  filter :payment_status

  show do
    attributes_table do
      row :customer_name
      row :email
      row :address
      row :city
      row :province
      row :postal_code
      row :subtotal
      row :tax
      row :total
      row :status
      row :payment_status
    end

    panel "Order Items" do
      table_for resource.order_items do
        column :product
        column :quantity
        column :unit_price
      end
    end
  end
end
