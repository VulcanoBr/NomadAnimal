# app/controllers/home_controller.rb
class HomeController < ApplicationController
  # skip_before_action :check_email_confirmation

  allow_unauthenticated_access only: %i[ index about contact send_contact products services ]

  layout "landing"

  def index
    # Redireciona para dashboard se já estiver logado
    #if logged_in?
    #  redirect_to dashboard_path
    #  return
    #end

    # Dados para a landing page
    @services = Service.all #active.limit(6)
    @featured_products = Product.active.order(Arel.sql("RANDOM()")).limit(4)
    @testimonials = get_testimonials
  end

  def products
    @query = params[:q]
    @category_id = params[:category_id]

    @categories = Category.order(:name)

    @products = Product
      .active
      .includes(:category)
      .order(created_at: :desc)

    if @query.present?
      @products = @products.where("products.name ILIKE ?", "%#{@query}%")
    end

    if @category_id.present?
      @products = @products.where(category_id: @category_id)
    end
  end

  def services
    @query = params[:q]

    @services = Service
                  .where(active: true)
                  .order(:name)

    if @query.present?
      @services = @services.where("name ILIKE ?", "%#{@query}%")
    end
  end

  def about; end

  def contact
    @contact_message = ContactMessage.new
  end

  def send_contact
    @contact_message = ContactMessage.new(contact_params)
    
    if @contact_message.valid?
      # Envia o email
      ContactMailer.contact_email(@contact_message).deliver_now
      
      flash[:success] = "Mensagem enviada com sucesso! Entraremos em contato em breve."
      redirect_to root_path
    else
      flash.now[:alert] = "Por favor, corrija os erros abaixo."
      render :contact, status: :unprocessable_entity
    end
  end

  private

  def get_testimonials
    # Dados estáticos de depoimentos (pode vir do banco depois)
    [
      {
        name: "Maria Silva",
        role: "Tutora do Rex",
        avatar: "MS",
        content: "Excelente atendimento! Meu Rex adora vir aqui. A equipe é super atenciosa e profissional.",
        rating: 5
      },
      {
        name: "João Santos",
        role: "Tutor da Luna",
        avatar: "JS",
        content: "Melhor petshop da região! Produtos de qualidade e serviços impecáveis. Recomendo!",
        rating: 5
      },
      {
        name: "Ana Costa",
        role: "Tutora do Bob",
        avatar: "AC",
        content: "Meu gato ficou lindo após a tosa! Profissionais experientes e carinhosos com os pets.",
        rating: 5
      }
    ]
  end

  def contact_params
    params.require(:contact_message).permit(
      :name,
      :email,
      :phone,
      :subject,
      :message
    )
  end
end





