class CheckoutsController < ApplicationController
  def show
    @cart = session[:cart] || {}
    @products = Product.where(id: @cart.keys)
    @provinces = Province.order(:name)

    if @products.empty?
      redirect_to cart_path, alert: "Your cart is empty."
      return
    end

    @province_record = Province.find_by(name: params[:province]) ||
                       current_customer&.province ||
                       Province.find_by!(name: "Manitoba")

    @tax_rate = @province_record.total_tax_rate
    @subtotal = @products.sum { |p| p.current_price * @cart[p.id.to_s].to_i }
    @tax = (@subtotal * @tax_rate).round(2)
    @total = @subtotal + @tax
  end

  def create
    cart = session[:cart] || {}
    products = Product.where(id: cart.keys)
    province_record = Province.find_by(id: params[:province_id])

    if products.empty?
      redirect_to cart_path, alert: "Your cart is empty."
      return
    end

    unless province_record
      redirect_to checkout_path, alert: "Please select a valid province."
      return
    end

    subtotal = products.sum { |p| p.current_price * cart[p.id.to_s].to_i }
    tax_rate = province_record.total_tax_rate
    tax = (subtotal * tax_rate).round(2)

    Order.transaction do
      if customer_signed_in?
        current_customer.update!(
          full_name: params[:customer_name],
          address: params[:address],
          city: params[:city],
          postal_code: params[:postal_code],
          province: province_record
        )
      end

      @order = Order.create!(
        customer_name: params[:customer_name],
        email: params[:email],
        address: params[:address],
        city: params[:city],
        province: province_record.name,
        postal_code: params[:postal_code],
        subtotal: subtotal,
        tax: tax,
        tax_rate: tax_rate,
        total: subtotal + tax,
        status: "pending",
        customer: customer_signed_in? ? current_customer : nil
      )

      products.each do |product|
        quantity = cart[product.id.to_s].to_i
        raise "Insufficient stock for #{product.name}" if quantity < 1 || quantity > product.stock_quantity

        @order.order_items.create!(
          product: product,
          quantity: quantity,
          unit_price: product.current_price
        )

        product.update!(stock_quantity: product.stock_quantity - quantity)
      end
    end

    session[:cart] = {}
    redirect_to order_path(@order), notice: "Your order was placed successfully!"
  rescue ActiveRecord::RecordInvalid => e
    redirect_to checkout_path, alert: e.message
  rescue RuntimeError => e
    redirect_to checkout_path, alert: e.message
  end
end
