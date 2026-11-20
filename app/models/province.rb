class Province < ApplicationRecord
  has_many :customers

  validates :name, presence: true, uniqueness: true

  validates :gst_rate, :pst_rate, :hst_rate,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 },
            allow_nil: true

  def total_tax_rate
    gst_rate.to_d + pst_rate.to_d + hst_rate.to_d
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[id name gst_rate pst_rate hst_rate created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[customers]
  end
end
