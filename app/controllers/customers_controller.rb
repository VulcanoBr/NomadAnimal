# app/controllers/customers_controller.rb
class CustomersController < ApplicationController

  before_action :authorize_customer, except: [:pets]
  before_action :set_customer, only: %i[ show edit update destroy ]

  def pets
    @customer = Customer.find(params[:id])
    authorize @customer, :pets?
    render json: @customer.pets.select(:id, :name)
  end

  def index
    # Filtro de busca simples por nome ou CPF
    @customers = if params[:query].present?
      Customer.where("name ILIKE ? OR cpf LIKE ?", "%#{params[:query]}%", "%#{params[:query]}%")
    else
      Customer.all
    end.order(name: :asc).page(params[:page]) # Assumindo uso de paginação como 'kaminari' ou 'pagy'
  end

  def show
    @pets = @customer.pets # Para listar os pets do cliente na ficha dele
  end

  def new
    @customer = Customer.new
  end

  def edit
  end

  def create
    @customer = Customer.new(customer_params)

    if @customer.save
      redirect_to @customer, notice: "Cliente cadastrado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @customer.update(customer_params)
      redirect_to @customer, notice: "Dados do cliente atualizados."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @customer.destroy
    redirect_to customers_path, notice: "Cliente removido do sistema."
  end

  private

  def authorize_customer
    authorize Customer
  end

  def set_customer
    @customer = Customer.find(params[:id])
  end

  def customer_params
    params.require(:customer).permit(:name, :cpf, :phone, :email, :zip_code, :street, :number, 
                    :complement, :neighborhood, :city, :state, :status)
  end
end