module Api
    class OrdersController < ApplicationController
      protect_from_forgery with: :null_session
  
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
        order = Order.new(order_params)
        if order.save
          render json: order, status: :created
        else
          render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
        end
      end
  
      # GET /api/orders/dashboard
      def dashboard
        data = Order.group("DATE(created_at)")
                    .select("DATE(created_at) as day, COUNT(*) as total_orders, SUM(total_amount) as total_amount")
  
        result = data.map do |row|
          {
            day: row.day.strftime("%Y-%m-%d"),
            total_orders: row.total_orders.to_i,
            total_amount: row.total_amount.to_f
          }
        end
  
        render json: result
      end
  
      private
  
      def order_params
        params.require(:order).permit(:car_id, :customer_id, :status, service_ids: [])
      end
    end
  end
  