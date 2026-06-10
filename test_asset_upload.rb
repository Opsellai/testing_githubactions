# Run with: rails runner test_asset_upload.rb

# Configuration - UPDATE THESE VALUES BEFORE RUNNING
TEST_USER_ID = 1
TEST_IMAGE_PATH = "test/fixtures/files/test_image.jpg"

begin
  user = User.find(TEST_USER_ID)

  puts "=" * 60
  puts "Google Ads Asset Upload Test"
  puts "=" * 60
  puts "Testing with user: #{user.email}"
  puts "Refresh token present: #{user.refresh_token.present?}"
  puts "Google Customer ID: #{user.google_customer_id || ENV['GOOGLE_CUSTOMER_ID']}"
  puts "Developer token present: #{ENV['GOOGLE_DEVELOPER_TOKEN'].present?}"
  puts "=" * 60

  # Create test asset upload
  asset_upload = user.asset_uploads.new(
    name: "Test Image Upload #{Time.now.iso8601}",
    asset_type: :image,
    status: :pending
  )

  # Attach test file
  if File.exist?(TEST_IMAGE_PATH)
    asset_upload.file.attach(
      io: File.open(TEST_IMAGE_PATH),
      filename: File.basename(TEST_IMAGE_PATH),
      content_type: "image/jpeg"
    )
    puts "✅ Test file attached: #{File.basename(TEST_IMAGE_PATH)}"
  else
    puts "❌ Test image not found at: #{TEST_IMAGE_PATH}"
    puts "Please place a test JPG file at this path or update TEST_IMAGE_PATH"
    exit 1
  end

  if asset_upload.save
    puts "\n✅ AssetUpload created successfully (ID: #{asset_upload.id})"
    
    service = GoogleAdsAssetService.new(user: user, asset_upload: asset_upload)
    
    puts "\n🔄 Connecting to Google Ads API v24..."
    
    result = service.create_asset
    
    puts "\n" + "=" * 60
    
    if result[:success]
      puts "✅ SUCCESS! Asset created in Google Ads"
      puts "Resource Name: #{result[:resource_name]}"
      
      asset_upload.update!(
        status: :completed,
        google_asset_resource_name: result[:resource_name]
      )
      
      puts "\n✅ AssetUpload marked as completed"
      puts "\nYou can now use this asset to create ads in Phase 3"
    else
      puts "❌ FAILED to create asset"
      puts "Error: #{result[:error]}"
      
      asset_upload.update!(
        status: :failed,
        error_message: result[:error]
      )
    end
    
    puts "=" * 60
    
  else
    puts "\n❌ Failed to create AssetUpload"
    puts asset_upload.errors.full_messages
  end

rescue ActiveRecord::RecordNotFound
  puts "❌ Test user with ID #{TEST_USER_ID} not found"
  puts "Please update TEST_USER_ID to an existing user that has authenticated with Google"
rescue => e
  puts "\n❌ Unexpected error:"
  puts e.message
  puts e.backtrace.first(5).join("\n")
end