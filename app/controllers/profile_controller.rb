# app/controllers/profile_controller.rb
class ProfileController < ApplicationController
  before_action :authenticate_user!

  # GET /profile
  def show
    @user = current_user
  end

  # GET /profile/edit
  def edit
    @user = current_user
  end

  # PATCH /profile
  def update
    @user = current_user
    
    if @user.update(profile_params)
      log_audit("profile_updated", @user, @user.previous_changes)
      flash[:success] = "Perfil atualizado com sucesso!"
      redirect_to profile_path
    else
      flash.now[:alert] = "Não foi possível atualizar o perfil."
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:name, :phone, :address)
  end
end