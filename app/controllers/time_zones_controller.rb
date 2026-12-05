class TimeZonesController < ApplicationController
  def edit
    @user = Current.user
  end

  def update
    @user = Current.user
    if @user.update(time_zone_params)
      redirect_to root_path, notice: "Time zone updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def time_zone_params
      params.expect(user: [ :time_zone ])
    end
end
