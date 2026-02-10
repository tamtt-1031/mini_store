module AdminHelper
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
