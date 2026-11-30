
ActiveAdmin.register OrderItem do
  permit_params :order_id, :product_id, :quantity, :unit_price

  index do
    selectable_column
    id_column
    column :order
    column :product
    column :quantity
    column :unit_price
    actions
  end

  filter :order
  filter :product

  form do |f|
    f.inputs "Order Item Details" do
      f.input :order
      f.input :product
      f.input :quantity
      f.input :unit_price
    end

    f.actions
  end
end
