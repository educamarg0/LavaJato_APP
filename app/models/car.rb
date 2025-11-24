class Car < ApplicationRecord
    # Associações (Adicione as suas, se já existirem)
    belongs_to :customer, optional: false                                                    
    has_many :orders
  
    # Validações
    # 1. Placa é obrigatória e única
    validates :license_plate, presence: { message: "A placa do veículo é obrigatória." }
    validates :license_plate, uniqueness: { case_sensitive: true, message: "Esta placa já está cadastrada." }
    
    # 2. Modelo é obrigatório
    validates :model, presence: { message: "O modelo do veículo é obrigatório." }
    
    # Opcional: Padroniza a placa (crucial para o find_or_create_by!)
    before_validation :format_license_plate
    
    private
    
    def format_license_plate
      # Remove espaços e hífens e coloca em maiúsculas (ex: abc1234 -> ABC1234)
      self.license_plate = self.license_plate.upcase.gsub(/[^A-Z0-9]/, '') if self.license_plate.present?
    end
  end