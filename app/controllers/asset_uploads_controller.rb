class AssetUploadsController < ApplicationController
  before_action :authenticate_user!

  def index
    @asset_uploads = current_user.asset_uploads.order(created_at: :desc)
  end

  def new
    @asset_upload = current_user.asset_uploads.new
  end

  def create
    @asset_upload = current_user.asset_uploads.new(asset_upload_params)
    @asset_upload.name = params.dig(:asset_upload, :file)&.original_filename || "Uploaded file"

    if params[:google_customer_id].present?
      current_user.update(google_customer_id: params[:google_customer_id])
    end

    if @asset_upload.save
      result = GoogleAdsAssetService.new(user: current_user, asset_upload: @asset_upload).create_asset

      if result[:success]
        @asset_upload.update(status: :completed, google_asset_resource_name: result[:resource_name])
        flash[:notice] = "Asset uploaded and pushed to Google Ads successfully. Resource name: #{result[:resource_name]}"
        redirect_to asset_uploads_path
      else
        @asset_upload.update(status: :failed, error_message: result[:error])
        Rails.logger.error "GOOGLE ADS API ERROR: #{result[:error]}"
        flash.now[:alert] = "Upload saved, but Google Ads asset creation failed: #{result[:error]}"
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:alert] = "There was a problem saving your upload."
      render :new, status: :unprocessable_entity
    end
  end

  private

  def asset_upload_params
    params.require(:asset_upload).permit(:asset_type, :file)
  end
end
