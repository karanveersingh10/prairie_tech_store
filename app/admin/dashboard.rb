
# frozen_string_literal: true

ActiveAdmin.register_page "Dashboard" do
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard") }

  content title: "Prairie Tech Store Dashboard" do

    columns do
      column do
        panel "Total Products" do
          para Product.count
        end
      end

      column do
        panel "Total Categories" do
          para Category.count
        end
      end

      column do
        panel "Total Orders" do
          para defined?(Order) ? Order.count : 0
        end
      end

      column do
        panel "Total Customers" do
          para defined?(Customer) ? Customer.count : 0
        end
      end
    end

    panel "Recent Orders" do
      if defined?(Order) && Order.exists?
        table_for Order.order(created_at: :desc).limit(5) do
          column("Order ID") { |order| "##{order.id}" }
          column("Date") { |order| order.created_at.strftime("%B %d, %Y") }
          column("Status") do |order|
            order.respond_to?(:status) ? order.status : "Not available"
          end
        end
      else
        para "No orders have been placed yet."
      end
    end

    columns do
      column do
        panel "Product Management" do
          para link_to("Manage Products", admin_products_path)
          para link_to("Manage Categories", admin_categories_path)
        end
      end

      column do
        panel "Order Management" do
          para link_to("Manage Orders", admin_orders_path)
          para link_to("Manage Provinces", admin_provinces_path)
        end
      end
    end

  end
end
