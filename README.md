# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
grep -R "resources :abouts\|resources :contacts" config/routes.rb
grep -R "About\|Contact\|about\|contact" app/admin config/routes.rb

#Seed-
bin/rails runner 'puts "Categories: #{Category.count}"; puts "Products: #{Product.count}"'

Category.includes(:products).each { |c| puts "#{c.name}: #{c.products.count} products" }'

#To locate script
echo "===== POSSIBLE DATA FILES ====="
find . -not -path './.git/*' -not -path './vendor/*' -not -path './tmp/*' -not -path './log/*' \
  \( -iname '*scrap*' -o -iname '*seed*' -o -iname '*.csv' -o -iname '*import*' -o -iname '*data*' \) -type f

echo "===== DATA EXTRACTION REFERENCES ====="
grep -RniE 'Nokogiri|open-uri|CSV\.foreach|CSV\.read|CSV\.parse|HTTParty|Faraday|URI\.open|JSON\.parse' \
  app db lib config 2>/dev/null

 # Find lib
 cd ~/prairie_tech_store
find lib db -type f

# API 
bin/rails runner 'load "lib/import_products_from_api.rb"'
bin/rails runner 'puts Product.where("sku LIKE ?", "API-DJ-%").count'

# 2
cd ~/prairie_tech_store
bin/rails server