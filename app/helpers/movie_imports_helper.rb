module MovieImportsHelper
  def status_badge_color(status)
    case status
    when 'completed' then 'success'
    when 'processing' then 'primary'
    when 'failed' then 'danger'
    else 'secondary'
    end
  end
end