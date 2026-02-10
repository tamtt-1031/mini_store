module Admin
  module ApplicationHelper
    def flash_class(level)
      case level.to_sym
      when :notice
        'bg-blue-50 border-l-4 border-blue-400 text-blue-700'
      when :success
        'bg-green-50 border-l-4 border-green-400 text-green-700'
      when :alert, :error
        'bg-red-50 border-l-4 border-red-400 text-red-700'
      when :warning
        'bg-yellow-50 border-l-4 border-yellow-400 text-yellow-700'
      else
        'bg-gray-50 border-l-4 border-gray-400 text-gray-700'
      end
    end

    def order_status_class(order_status)
      case order_status.to_sym
      when :pending
        'bg-yellow-100 text-yellow-800'
      when :processing
        'bg-blue-100 text-blue-800'
      when :shipped
        'bg-purple-100 text-purple-800'
      when :delivered
        'bg-green-100 text-green-800'
      when :cancelled
        'bg-red-100 text-red-800'
      else
        'bg-gray-100 text-gray-800'
      end
    end

    def stock_status_class(quantity)
      if quantity.zero?
        'bg-red-100 text-red-800'
      elsif quantity <= 5
        'bg-red-100 text-red-800'
      elsif quantity <= 10
        'bg-yellow-100 text-yellow-800'
      else
        'bg-green-100 text-green-800'
      end
    end

    def publish_status_badge(published)
      if published
        content_tag(:span, 'Published',
                    class: 'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800')
      else
        content_tag(:span, 'Draft',
                    class: 'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800')
      end
    end

    def format_currency(amount)
      number_to_currency(amount, unit: '$', precision: 2)
    end

    def admin_page_title(title)
      content_for(:title) { "#{title} - Mini Store Admin" }
    end
  end
end
