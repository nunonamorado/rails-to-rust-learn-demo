module ApplicationHelper
  BADGE_COLORS = {
    "open" => "bg-blue-100 text-blue-800",
    "in_progress" => "bg-amber-100 text-amber-800",
    "resolved" => "bg-green-100 text-green-800",
    "low" => "bg-gray-100 text-gray-700",
    "normal" => "bg-gray-100 text-gray-700",
    "high" => "bg-red-100 text-red-800"
  }.freeze

  def badge(value)
    tag.span value.humanize, class: "inline-block whitespace-nowrap rounded-full px-2.5 py-0.5 text-xs font-medium #{BADGE_COLORS.fetch(value)}"
  end

  def button_classes
    "inline-block rounded-md bg-blue-600 px-3.5 py-2 font-medium text-white hover:bg-blue-500 cursor-pointer"
  end

  def input_classes
    "mt-1 block w-full rounded-md border border-gray-400 bg-white px-3 py-2 focus:outline-blue-600"
  end
end
