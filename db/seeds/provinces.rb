rates = [
  [ "Alberta", 0.05, 0.00, 0.00 ],
  [ "British Columbia", 0.05, 0.07, 0.00 ],
  [ "Manitoba", 0.05, 0.07, 0.00 ],
  [ "New Brunswick", 0.00, 0.00, 0.15 ],
  [ "Newfoundland and Labrador", 0.00, 0.00, 0.15 ],
  [ "Northwest Territories", 0.05, 0.00, 0.00 ],
  [ "Nova Scotia", 0.00, 0.00, 0.14 ],
  [ "Nunavut", 0.05, 0.00, 0.00 ],
  [ "Ontario", 0.00, 0.00, 0.13 ],
  [ "Prince Edward Island", 0.00, 0.00, 0.15 ],
  [ "Quebec", 0.05, 0.09975, 0.00 ],
  [ "Saskatchewan", 0.05, 0.06, 0.00 ],
  [ "Yukon", 0.05, 0.00, 0.00 ]
]

rates.each do |name, gst, pst, hst|
  province = Province.find_or_initialize_by(name: name)
  province.update!(gst_rate: gst, pst_rate: pst, hst_rate: hst)
end

puts "Created #{Province.count} provinces and territories"
