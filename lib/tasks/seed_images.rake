namespace :db do
  desc 'Seed product images'
  task seed_images: :environment do
    require 'open-uri'

    puts 'Adding images to products...'

    # Method to get image keyword based on product name
    def get_image_keyword(product_name)
      name_lower = product_name.downcase

      # Electronics
      return 'smartphone' if name_lower.include?('smartphone')
      return 'laptop' if name_lower.include?('laptop')
      return 'tablet' if name_lower.include?('tablet')
      return 'headphones' if name_lower.include?('headphones')
      return 'camera' if name_lower.include?('camera')

      # Clothing
      return 'tshirt' if name_lower.include?('t-shirt')
      return 'jeans' if name_lower.include?('jeans')
      return 'dress' if name_lower.include?('dress')
      return 'jacket' if name_lower.include?('jacket')
      return 'shoes' if name_lower.include?('shoes')

      # Books
      return 'book' if name_lower.include?('book')

      # Home & Garden
      return 'lamp' if name_lower.include?('lamp')
      return 'chair' if name_lower.include?('chair')
      return 'table' if name_lower.include?('table')
      return 'plant' if name_lower.include?('plant')
      return 'tools' if name_lower.include?('tool')

      # Sports
      return 'basketball' if name_lower.include?('basketball')
      return 'tennis' if name_lower.include?('tennis')
      return 'yoga' if name_lower.include?('yoga')
      return 'dumbbell' if name_lower.include?('dumbbell')
      return 'bicycle' if name_lower.include?('bicycle')

      # Default fallback
      'product'
    end

    count = 0
    Product.find_each do |product|
      next if product.images.attached?

      begin
        # Get appropriate keyword for the product
        keyword = get_image_keyword(product.name)

        # Use Picsum Photos API - choose image ID based on product category
        # Using deterministic ID based on product ID to get consistent images
        image_id = (((product.id * 7) + 10) % 200) + 1
        url = "https://picsum.photos/id/#{image_id}/800/600"

        puts "\nFetching image for '#{product.name}' (keyword: #{keyword})"

        # Download and attach image
        downloaded_image = URI.open(url)
        product.images.attach(
          io: downloaded_image,
          filename: "#{keyword}-#{product.id}.jpg",
          content_type: 'image/jpeg'
        )

        count += 1
        print '.'
        sleep 0.1 # Small delay to avoid rate limiting
      rescue StandardError => e
        puts "\nError for product #{product.id} (#{product.name}): #{e.message}"
      end
    end

    puts "\n✅ Completed! #{count} images added."
    puts "Total products with images: #{Product.where(id: Product.joins(:images_attachments).select(:id)).count}"
  end
end
