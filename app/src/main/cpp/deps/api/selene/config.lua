-- Configuração padrão das cenas e do diálogo de saída da Selene.
-- O histórico é gerenciado por selene.graphics.scenes; o Launcher só executa contextos.
return {
  history = true,     -- true: ESC/Voltar percorre o histórico de selene.graphics.scenes
  exit_popup = true,  -- true: exibe o diálogo quando não há mais cenas anteriores
}
