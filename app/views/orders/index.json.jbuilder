<% flash.each do |key, message| %>
  <% alert_class =
    case key.to_sym
    when :notice then "alert alert-success alert-dismissible fade show"
    when :alert  then "alert alert-warning alert-dismissible fade show"
    when :error  then "alert alert-danger alert-dismissible fade show"
    else "alert alert-info alert-dismissible fade show"
    end
  %>

  <div class="<%= alert_class %>" role="alert" id="flash-message">
    <%= message %>
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
  </div>
<% end %>
