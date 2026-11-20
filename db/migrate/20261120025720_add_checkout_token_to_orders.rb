class AddCheckoutTokenToOrders < ActiveRecord::Migration[7.2]
  def up
    add_column :orders, :checkout_token, :string

    require "securerandom"
    connection.select_values("SELECT id FROM orders WHERE checkout_token IS NULL").each do |id|
      token = SecureRandom.hex(24)
      connection.execute(
        "UPDATE orders SET checkout_token = #{connection.quote(token)} WHERE id = #{connection.quote(id)}"
      )
    end

    add_index :orders, :checkout_token, unique: true
  end

  def down
    remove_index :orders, :checkout_token
    remove_column :orders, :checkout_token
  end
end
