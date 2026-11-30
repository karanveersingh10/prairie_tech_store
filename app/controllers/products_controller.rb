
class ProductsController < ApplicationController
  def index
    @categories = Category.all
    @products = Product.includes(:category).where(active: true)

    if params[:search].present?
      keyword = "%#{params[:search].strip}%"
      @products = @products.where(
        "products.name LIKE :keyword OR products.description LIKE :keyword OR products.brand LIKE :keyword",
        keyword: keyword
      )
    end

    if params[:category_id].present?
      @products = @products.where(category_id: params[:category_id])
    end

    case params[:filter]
    when "sale"
      @products = @products.where.not(sale_price: nil)
                           .where("sale_price < current_price")
    when "new"
      @products = @products.where(created_at: 3.days.ago..Time.current)
    when "updated"
      @products = @products.where(updated_at: 3.days.ago..Time.current)
                           .where("created_at < ?", 3.days.ago)
    end

    @products = @products.order(:name).page(params[:page]).per(6)
  end

  def show
    @product = Product.find(params[:id])
  end
end
