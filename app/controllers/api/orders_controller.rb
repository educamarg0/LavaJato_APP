module Api
  class OrdersController < ApplicationController
    protect_from_forgery with: :null_session

    STATUS_MAP = {
      "pendente" => "pending",
      "em_andamento" => "in_progress",
      "finalizado" => "completed",
      "cancelado" => "canceled"
    }

    # GET /api/orders
    def index
      orders = Order.includes(:car, :customer, :services)

      # Filtro por placa
      if params[:plate].present?
        orders = orders.joins(:car).where("cars.license_plate ILIKE ?", "%#{params[:plate]}%")
      end

      # Filtro por intervalo de datas
      if params[:start_date].present? && params[:end_date].present?
        start_date = Date.parse(params[:start_date]) rescue nil
        end_date   = Date.parse(params[:end_date]) rescue nil
        orders = orders.where(created_at: start_date.beginning_of_day..end_date.end_of_day) if start_date && end_date
      end

      render json: orders.map { |o|
        {
          id: o.id,
          status: o.status,
          total_amount: o.total_amount,
          created_at: o.created_at.strftime("%Y-%m-%d %H:%M"),
          car: {
            id: o.car.id,
            model: o.car.model,
            plate: o.car.license_plate
          },
          customer: o.customer ? { id: o.customer.id, name: o.customer.name } : nil,
          services: o.services.map { |s| { id: s.id, name: s.name, price: s.price } }
        }
      }
    end

    # POST /api/orders
    def create
      customer_attrs = order_params[:customer_attributes]
      car_attrs = order_params[:car_attributes]
    
      # Cliente
      customer = Customer.find_by(phone: customer_attrs[:phone])
      customer.update(name: customer_attrs[:name]) if customer && customer.name != customer_attrs[:name]
      customer ||= Customer.create!(customer_attrs)
    
      # Carro
      car = customer.cars.find_by(license_plate: car_attrs[:license_plate])
      car.update(model: car_attrs[:model]) if car && car.model != car_attrs[:model]
      car ||= customer.cars.create!(car_attrs)
    
      # Ordem
      order = Order.new(
        notes: order_params[:notes],
        status: STATUS_MAP[order_params[:status]],  # <-- convertido aqui
        customer: customer,
        car: car,
        service_ids: order_params[:service_ids]
      )
    
      if order.save
        render json: order, status: :created
      else
        render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
      end
    end
    
    private
    
    def order_params
      params.require(:order).permit(
        :notes,
        :status,
        service_ids: [],
        customer_attributes: [:name, :phone],
        car_attributes: [:license_plate, :model]
      )
    end
  end
end
