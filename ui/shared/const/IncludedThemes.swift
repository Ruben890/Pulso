extension ControllerTheme {
  static let blueCamo = Self(
    version: 1, name: "Camuflaje azul", pattern: .camo, shell: "#0765E9", grip: "#103899",
    accent: "#3FC6FF", opacity: 100)
  static let included: [Self] = [
    blueCamo,
    .init(
      version: 1, name: "Camuflaje verde", pattern: .camo, shell: "#168454", grip: "#13452C",
      accent: "#60D982", opacity: 100),
    .init(
      version: 1, name: "Guardia", pattern: .camo, shell: "#59613D", grip: "#343328",
      accent: "#C8BB89", opacity: 100),
    .init(
      version: 1, name: "Cristal polar", pattern: .glass, shell: "#60CAFF", grip: "#BDDFFF",
      accent: "#F1FCFF", opacity: 54),
    .init(
      version: 1, name: "Cristal violeta", pattern: .glass, shell: "#8944DE", grip: "#D684FF",
      accent: "#FFCFFF", opacity: 62),
    .init(
      version: 1, name: "Soldado", pattern: .camo, shell: "#0076FA", grip: "#0742B6",
      accent: "#40CFFF", opacity: 100),
    .init(
      version: 1, name: "Halo · Orbital", pattern: .armor, shell: "#687942", grip: "#272E26",
      accent: "#FBB447", opacity: 100),
    .init(
      version: 1, name: "Mario · 8-bit", pattern: .pixels, shell: "#E62233", grip: "#1657CD",
      accent: "#FFE050", opacity: 100),
    .init(
      version: 1, name: "Assassin’s Creed · Sombra", pattern: .chevron, shell: "#E9EDF6",
      grip: "#2B3043", accent: "#BD1732", opacity: 100),
    .init(
      version: 1, name: "Neón", pattern: .stripes, shell: "#28204A", grip: "#EF2788",
      accent: "#30E7DE", opacity: 100),
    .init(
      version: 1, name: "Ártico", pattern: .camo, shell: "#D3E2F1", grip: "#415674",
      accent: "#7F97A6", opacity: 95),
    .init(
      version: 1, name: "Soldado verde", pattern: .camo, shell: "#779153", grip: "#353F33",
      accent: "#B9A67A", opacity: 100),
  ]
}
