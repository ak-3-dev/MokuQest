class QuestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_quest, only: [ :show, :edit, :update, :destroy ]
  before_action :ensure_correct_user, only: [ :edit, :update, :destroy ]

  def index
    @quests = Quest.order(created_at: :desc).page(params[:page]).per(10)
  end

  def new
    redirect_to new_ai_plan_path
  end

  def create
    @quest = current_user.quests.build(quest_params)
    if @quest.save
      redirect_to quests_path, notice: "新しいクエスト「#{@quest.title}」を受注しました！"
    else
      @quests = Quest.all.order(created_at: :desc)
      render :index
    end
  end

  def show
    @ai_plan = @quest.ai_plan

    if @ai_plan.present?
      @completed_count = @ai_plan.completed_days_count
      @total_count = @ai_plan.period_days
      @progress =
        if @total_count.positive?
          (@completed_count.to_f / @total_count * 100).round
        else
          0
        end
    end
  end

  def edit
  end

  def update
    if @quest.update(quest_params)
      redirect_to quest_path(@quest), notice: "クエスト「#{@quest.title}」の作戦を変更しました！"
    else
      render :edit
    end
  end

  def destroy
    @quest.destroy
    redirect_to quests_path, notice: "クエスト「#{@quest.title}」を取り消しました"
  end

  private

  def set_quest
    @quest = Quest.find(params[:id])
  end

  def quest_params
    params.require(:quest).permit(:title, :body, :status)
  end

  def ensure_correct_user
    if @quest.user != current_user
      redirect_to quests_path, alert: "他人のクエストを操作する権限がありません。"
    end
  end
end
