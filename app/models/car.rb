class Car < ApplicationRecord
  belongs_to :customer
  has_many :orders

  validates :license_plate, presence: { message: "A placa do veículo é obrigatória." }
  validates :model,         presence: { message: "O modelo do veículo é obrigatório." }

  # Só valida unicidade ao criar (evita erro quando o carro já existe)
  validates :license_plate, uniqueness: { case_sensitive: false,
                                          message: "Esta placa já está cadastrada." },
                            on: :create

  before_validation :format_license_plate

  private

  def format_license_plate
    self.license_plate = self.license_plate.upcase.gsub(/[^A-Z0-9]/, '') if self.license_plate.present?
  end
end
