class OrderService < ApplicationRecord
  belongs_to :order
  belongs_to :service

  # Valida somente depois que a ordem já existe
  validates :service_id, uniqueness: { scope: :order_id }, if: -> { order_id.present? }
end
