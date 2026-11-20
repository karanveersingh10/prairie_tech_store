ActiveAdmin.register Province do
  permit_params :name, :gst_rate, :pst_rate, :hst_rate

  filter :name

  index do
    selectable_column
    id_column
    column :name
    column("GST") { |p| number_to_percentage(p.gst_rate.to_d * 100, precision: 3) }
    column("PST") { |p| number_to_percentage(p.pst_rate.to_d * 100, precision: 3) }
    column("HST") { |p| number_to_percentage(p.hst_rate.to_d * 100, precision: 3) }
    column("Total Tax") do |p|
      number_to_percentage(p.total_tax_rate * 100, precision: 3)
    end
    actions
  end

  show do
    attributes_table do
      row :id
      row :name
      row("GST") { |p| number_to_percentage(p.gst_rate.to_d * 100, precision: 3) }
      row("PST") { |p| number_to_percentage(p.pst_rate.to_d * 100, precision: 3) }
      row("HST") { |p| number_to_percentage(p.hst_rate.to_d * 100, precision: 3) }
      row("Total Tax") do |p|
        number_to_percentage(p.total_tax_rate * 100, precision: 3)
      end
    end
  end

  form do |f|
    f.inputs "Province / Territory Tax Rates" do
      f.input :name
      f.input :gst_rate, as: :number, input_html: { min: 0, max: 1, step: 0.001 },
                         hint: "Example: 0.05 = 5%"
      f.input :pst_rate, as: :number, input_html: { min: 0, max: 1, step: 0.001 },
                         hint: "Example: 0.07 = 7%"
      f.input :hst_rate, as: :number, input_html: { min: 0, max: 1, step: 0.001 },
                         hint: "Example: 0.13 = 13%"
    end
    f.actions
  end
end
