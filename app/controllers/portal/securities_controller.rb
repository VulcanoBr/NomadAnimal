# app/controllers/portal/securities_controller.rb
module Portal
  class SecuritiesController < BaseController
    def edit
      @user = Current.user
    end

    def update
      @user = Current.user
      
      # Verifica se a senha atual está correta
      if !@user.authenticate(params[:current_password])
        @user.errors.add(:current_password, "está incorreta")
        return render :edit, status: :unprocessable_entity
      end

      if @user.update(password_params)
        redirect_to edit_portal_security_path, notice: "Sua senha foi alterada com sucesso!"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def password_params
      params.require(:user).permit(:password, :password_confirmation)
    end
  end
end