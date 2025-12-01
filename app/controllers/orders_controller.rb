class OrdersController < ApplicationController
  before_action :set_order, only: [:show, :edit, :update]

  def index
    @orders = Order.includes(:car, :customer, :services).order(created_at: :desc)
    @services = Service.all

    @orders = @orders.joins(:car).where("cars.license_plate ILIKE ?", "%#{params[:plate]}%") if params[:plate].present?

    if params[:start_date].present? && params[:end_date].present?
      start_date = Date.parse(params[:start_date]) rescue nil
      end_date = Date.parse(params[:end_date]) rescue nil
      @orders = @orders.where(created_at: start_date.beginning_of_day..end_date.end_of_day) if start_date && end_date
    else
      today = Date.current
      @orders = @orders.where(created_at: today.beginning_of_day..today.end_of_day)
    end

    @order = Order.new
    @order.build_customer
    @order.build_car
  end

  def new
    @order = Order.new
    @order.build_customer
    @order.build_car
    @services = Service.all

    render partial: "orders/modal", locals: { order: @order, services: @services }, layout: false
  end

  def create
    @services = Service.all
    customer_attrs = order_params[:customer_attributes]
    car_attrs = order_params[:car_attributes]

    customer = Customer.find_or_initialize_by(phone: customer_attrs[:phone])
    customer.name = customer_attrs[:name]
    customer.save!

    car = customer.cars.find_or_initialize_by(license_plate: car_attrs[:license_plate])
    car.model = car_attrs[:model]
    car.save!

    @order = Order.new(notes: order_params[:notes], customer: customer, car: car, service_ids: order_params[:service_ids])

    if @order.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("orders-table-body", partial: "orders/order_row", locals: { order: @order }),
            turbo_stream.update("modal", ""), # limpa o modal
            turbo_stream.append("flash", partial: "shared/flash", locals: { notice: "✅ Lavagem criada com sucesso!" }),
            turbo_stream.append("modals-js", "<script>var modalEl = document.querySelector('#modal .modal'); if(modalEl){bootstrap.Modal.getInstance(modalEl)?.hide();}</script>".html_safe)
          ]
        end
        format.html { redirect_to orders_path, notice: "Lavagem criada com sucesso!" }
      end
    else
      render partial: "orders/modal", locals: { order: @order, services: @services }, status: :unprocessable_entity
    end
  end

  def edit
    @services = Service.all
    render partial: "orders/modal", locals: { order: @order, services: @services }, layout: false
  end

  def update
    @services = Service.all
    if @order.update(order_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("order_row_#{@order.id}", partial: "orders/order_row", locals: { order: @order }),
            turbo_stream.update("modal", ""), # limpa o modal
            turbo_stream.append("flash", partial: "shared/flash", locals: { notice: "✅ Ordem atualizada!" }),
            turbo_stream.append("modals-js", "<script>var modalEl = document.querySelector('#modal .modal'); if(modalEl){bootstrap.Modal.getInstance(modalEl)?.hide();}</script>".html_safe)
          ]
        end
        format.html { redirect_to orders_path, notice: "Ordem atualizada!" }
      end
    else
      render partial: "orders/modal", locals: { order: @order, services: @services }, status: :unprocessable_entity
    end
  end

  private

  def set_order
    @order = Order.find(params[:id])
  end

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
