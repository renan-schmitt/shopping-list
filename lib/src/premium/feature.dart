/// O que a versão completa libera (coluna "Versão completa" do plano §5). Só entra aqui o que é pago:
/// acessibilidade e tudo o que é essencial para fazer a lista e usar no mercado são grátis e nunca
/// passam por este controle. O Plano Família (fase 3) é outro produto e fica de fora.
enum Feature {
  /// Sem anúncios (plano §3.7).
  noAds,

  /// "O que já comprei" sem limite de tempo; o grátis mostra os últimos 30 dias.
  fullHistory,

  /// Lembretes fora do app: lista grande, produto atrasado.
  // reminders,

  /// "Os de sempre": pôr os produtos fixos na lista com um toque.
  // usualItems,

  /// Atalho na tela do celular (widget).
  // homeScreenShortcut,

  /// Ordem das seções do meu mercado.
  sectionOrder,

  /// Ainda não implementado
  /// Temas decorativos: cores e estilos de papel. Nunca um tema mais fácil de ler.
  // decorativeThemes,

  /// Ainda não implementado
  /// "Quanto gastei" e estatísticas de gastos.
  // spending,

  /// Aviso ao chegar perto do mercado (fase 4).
  // nearStoreAlert,
}
