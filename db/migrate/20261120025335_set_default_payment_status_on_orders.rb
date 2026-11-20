class SetDefaultPaymentStatusOnOrders < ActiveRecord::Migration[7.2]
  def up
    change_column_default :orders, :payment_status, "pending"
    Order.reset_column_information
    Order.where(payment_status: nil).update_all(payment_status: "pending")
  end

  def down
    change_column_default :orders, :payment_status, nil
  end
end
