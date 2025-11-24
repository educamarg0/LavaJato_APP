class Order < ApplicationRecord
  belongs_to :customer, optional: true
  accepts_nested_attributes_for :customer

  belongs_to :car, optional: true
  accepts_nested_attributes_for :car

  has_many :order_services, dependent: :destroy
  has_many :services, through: :order_services

  # Status da ordem
  enum status: {
    pending: "pending",
    in_progress: "in_progress",
    completed: "completed",
    canceled: "canceled"
  }

  after_initialize :set_default_status, if: :new_record?
  after_save :calculate_total_amount

  validate :must_have_at_least_one_service

  private

  def must_have_at_least_one_service
    unless service_ids.present? && service_ids.reject(&:blank?).any?
      errors.add(:base, "Pelo menos um serviço deve ser selecionado para a ordem.")
    end
  end

  def set_default_status
    self.status ||= "pending"
  end

  def calculate_total_amount
    update_column(:total_amount, services.sum(:price))
  end
  
end
