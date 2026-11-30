
class Order < ApplicationRecord
  belongs_to :customer, optional: true
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :customer_name, :email, :address, :city,
            :province, :postal_code, presence: true

  validates :subtotal, :tax, :total,
            numericality: { greater_than_or_equal_to: 0 }

  validates :status,
            inclusion: { in: %w[pending processing shipped completed cancelled] }

  validates :payment_status,
            inclusion: { in: %w[pending paid failed refunded] },
            allow_nil: true

  before_validation :set_defaults, on: :create

  def self.ransackable_attributes(_auth_object = nil)
    %w[id customer_id customer_name email address city province postal_code
       subtotal tax total tax_rate status payment_status checkout_token
       stripe_session_id stripe_payment_intent_id created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[customer order_items products]
  end

  private

  def set_defaults
    self.status ||= "pending"
    self.payment_status ||= "pending"
    self.checkout_token ||= SecureRandom.hex(24)
  end
end
