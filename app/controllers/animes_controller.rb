class AnimesController < ApplicationController
  allow_unauthenticated_access only: [:index, :show, :random]
  before_action :resume_session, only: [:index, :show, :random]
  before_action :set_anime, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, only: [:edit, :update, :destroy]

  def index
    @animes = Anime.order(score: :desc, created_at: :desc)
    @animes = @animes.where("title ILIKE ?", "%#{params[:q]}%") if params[:q].present?

    @upcoming_anime = KitsuService.upcoming_anime
    @top_airing = KitsuService.top_airing_anime
  end

  def show
    @comments     = @anime.comments.includes(:user).order(created_at: :desc)
    @vote         = Current.user ? @anime.votes.find_by(user: Current.user) : nil
    @watch_status = Current.user ? Current.user.watch_statuses.find_by(anime: @anime) : nil
  end

  def random
    anime = Anime.order(Arel.sql("RANDOM()")).first
    if anime
      redirect_to anime
    else
      redirect_to animes_path, alert: "There are no anime in the database yet!"
    end
  end

  def new
    @anime = Anime.new
  end

  def create
    @anime = Anime.new(anime_params)
    @anime.score = 0
    
    if @anime.save
      redirect_to @anime, notice: "Anime was successfully added with its Kitsu cover!"
    else
      # This will trigger if the Kitsu API couldn't find an image for the title
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @anime.update(anime_params)
      redirect_to @anime, notice: "Anime was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @anime.destroy
    redirect_to animes_path, notice: "Anime was deleted."
  end

  private

  def set_anime
    @anime = Anime.find(params[:id])
  end

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path, alert: "Not authorized. Only admins can edit or delete."
    end
  end

  def anime_params
    # Notice :image_file is gone. Only title, description, trailer, and airing status.
    params.require(:anime).permit(:title, :description, :trailer_url, :airing_status)
  end
end
