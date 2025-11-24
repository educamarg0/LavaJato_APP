class OrdersController < ApplicationController
  before_action :set_order, only: [:show]

  def index
    @orders = Order.includes(:car, :customer, :services).order(created_at: :desc)
    @services = Service.all
  
    # Filtro por placa
    if params[:plate].present?
      @orders = @orders.joins(:car).where("cars.license_plate ILIKE ?", "%#{params[:plate]}%")
    end
  
    # Filtro por data
    if params[:start_date].present? && params[:end_date].present?
      start_date = Date.parse(params[:start_date]) rescue nil
      end_date = Date.parse(params[:end_date]) rescue nil
      if start_date && end_date
        @orders = @orders.where(created_at: start_date.beginning_of_day..end_date.end_of_day)
      end
    else
      # 🗓️ Sem filtro -> mostra só as lavagens do dia
      today = Date.current
      @orders = @orders.where(created_at: today.beginning_of_day..today.end_of_day)
    end
  
    # Cria objetos vazios pro modal
    @order = Order.new
    @order.build_customer
    @order.build_car
  end
  
  def new
    @order = Order.new
    @order.build_customer
    @order.build_car
    @services = Service.all

    if turbo_frame_request?
      render partial: "orders/modal", locals: { order: @order, services: @services }, layout: false
    else
      redirect_to orders_path, alert: "Abra a criação de ordem pelo dashboard."
    end
  end

  def create
    @services = Service.all
    customer_attrs = order_params[:customer_attributes]
    car_attrs = order_params[:car_attributes]
  
    # 🔹 Busca cliente pelo telefone (único)
    customer = Customer.find_by(phone: customer_attrs[:phone])
  
    if customer
      # Atualiza o nome se mudou
      customer.update(name: customer_attrs[:name]) if customer.name != customer_attrs[:name]
    else
      # Cria novo cliente se não existir
      customer = Customer.create!(customer_attrs)
    end
  
    # 🔹 Busca ou cria o carro vinculado a esse cliente
    car = customer.cars.find_by(license_plate: car_attrs[:license_plate])
    if car
      car.update(model: car_attrs[:model]) if car.model != car_attrs[:model]
    else
      car = customer.cars.create!(car_attrs)
    end
  
    # 🔹 Cria a ordem vinculando cliente e carro
    @order = Order.new(
      notes: order_params[:notes],
      customer: customer,
      car: car,
      service_ids: order_params[:service_ids]
    )
  
    if @order.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("orders-table-body", partial: "orders/order_row", locals: { order: @order }),
            turbo_stream.replace("modal", ""),
            turbo_stream.append("flash", partial: "shared/flash", locals: { notice: "✅ Lavagem criada com sucesso!" })
          ]
        end
        format.html { redirect_to orders_path, notice: "✅ Lavagem criada com sucesso!" }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render partial: "orders/modal", formats: [:html], locals: { order: @order, services: @services }, status: :unprocessable_entity
        end
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end
  
  private

def order_params
  params.require(:order).permit(
    :notes,
    service_ids: [],
    customer_attributes: [:name, :phone],
    car_attributes: [:license_plate, :model]
  )
end

end  
