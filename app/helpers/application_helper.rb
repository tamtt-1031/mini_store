module ApplicationHelper
  include Pagy::Frontend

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
end
