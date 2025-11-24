# app/helpers/orders_helper.rb

module OrdersHelper
  # Mapeia o status para a classe CSS do Bootstrap e um ícone (opcional)
  def status_badge(status)
    status_text = status.capitalize
    
    # Mapeamento de Cores para o Bootstrap
    class_name = case status.downcase
                 when 'pendente'
                   'bg-warning text-dark' # Amarelo para atenção
                 when 'concluido', 'pago'
                   'bg-success'          # Verde para sucesso
                 when 'cancelado'
                   'bg-danger'           # Vermelho para erro
                 when 'em andamento'
                   'bg-info text-dark'   # Azul claro para progresso
                 else
                   'bg-secondary'
                 end 
                 
    # Adicionamos 'rounded-pill' para um visual mais moderno (como um comprimido/pill)
    content_tag(:span, status_text, class: "badge #{class_name} rounded-pill")
  end
end
