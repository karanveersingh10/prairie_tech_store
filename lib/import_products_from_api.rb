
require "net/http"
require "json"

class ImportProductsFromApi
  def self.run
    url = URI("https://dummyjson.com/products?limit=100")
    response = Net::HTTP.get_response(url)

    unless response.is_a?(Net::HTTPSuccess)
      abort "API request failed: #{response.code}"
    end

    products = JSON.parse(response.body)["products"]

    category_ids = Category.pluck(:name, :id).to_h

    imported = 0

    products.each do |item|
      api_category = item["category"].to_s.downcase

      category_name =
        if api_category.include?("laptop")
          "Laptops"
        elsif api_category.include?("monitor")
          "Monitors"
        elsif api_category.include?("keyboard")
          "Keyboards"
        else
          "Accessories"
        end

      product = Product.find_or_initialize_by(
        sku: "API-DJ-#{item["id"]}"
      )

      product.assign_attributes(
        name: item["title"],
        description: item["description"],
        brand: item["brand"].presence || "Unknown",
        current_price: item["price"],
        stock_quantity: item["stock"] || 0,
        active: true,
        category_id: category_ids[category_name]
      )

      if product.save
        imported += 1
      else
        puts "Skipped #{item["title"]}: #{product.errors.full_messages.join(", ")}"
      end
    end

    puts "API import completed. Products imported or updated: #{imported}"
  end
end
