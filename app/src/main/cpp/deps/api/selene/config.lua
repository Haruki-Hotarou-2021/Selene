-- Configuração padrão das cenas e do diálogo de saída da Selene.
-- O histórico e o isolamento de orientação são gerenciados por selene.graphics.scenes.
return {
  history = true,                  -- true: ESC/Voltar percorre o histórico de cenas
  exit_popup = true,               -- true: exibe o diálogo quando não há cenas anteriores
  orientation_isolation = true,    -- true: cada cena preserva/restaura sua orientação Android
  default_orientation = "unspecified", -- orientação inicial de cada cena (Android)
}
