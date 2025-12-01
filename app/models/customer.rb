class Customer < ApplicationRecord
  has_many :orders
  has_many :cars

  validates :name, presence: { message: "O nome do cliente é obrigatório." }

  # Só valida unicidade quando CRIAR um novo cliente
  validates :phone, uniqueness: { message: "Este número de telefone já está cadastrado." }, on: :create

  VALID_PHONE_REGEX = /\A\(\d{2}\) \d{4,5}-\d{4}\z/
  validates :phone, presence: true,
                    format: { with: VALID_PHONE_REGEX, message: "deve estar no formato (11) 99999-9999" }

  before_save :capitalize_name

  private

  def capitalize_name
    self.name = self.name.split.map(&:capitalize).join(' ') if self.name.present?
  end
end
