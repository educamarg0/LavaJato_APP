class OrderService < ApplicationRecord
  # Associações
  belongs_to :order
  belongs_to :service

  # Validação de Unicidade
  # Garante que um mesmo serviço não seja adicionado duas vezes à mesma ordem
  validates :service_id, uniqueness: { scope: :order_id }
end