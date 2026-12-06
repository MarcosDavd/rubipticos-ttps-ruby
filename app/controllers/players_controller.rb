class PlayersController < ApplicationController
  allow_unauthenticated_access
  before_action :redirect_if_player, only: %i[new create]
  before_action :require_player, only: %i[edit update destroy show]

  def show
    @player=current_player
  end
  def new
    @player=Player.new
  end

  def create
    @player=Player.new(player_params)

    if @player.save
      start_player_session(@player)
      redirect_to after_player_url, notice: "¡Hola, #{@player.name}! Ya podés jugar."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @player=current_player
  end

  def update
    @player= Player.find(current_player.id)
    if @player.update(player_params)
      redirect_to root_path, notice: "Ahora te llamas #{@player.name}"
    else
        render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    end_player_session
    redirect_to new_player_path, notice: "Empezaste como nuevo jugador"
  end
  private

  def player_params
    params.require(:player).permit(:name)
  end

  def redirect_if_player
    redirect_to root_path, notice: "Ya estas jugando" if current_player
  end
end
