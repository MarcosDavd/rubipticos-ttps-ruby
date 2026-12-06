module PaginasHelper
  CRYPTIC_EXAMPLES = {
    "anagrama" => {
      what: "Se reordenan las letras del material.",
      indicators: "revuelto, loco, desordenado, roto",
      clue: "Sapo revuelto: un movimiento al caminar (4)", answer: "PASO",
      why: "Las letras de SAPO, reordenadas, forman PASO."
    },
    "oculta" => {
      what: "La respuesta está escrita de corrido dentro del material.",
      indicators: "esconde, oculta, guarda, en parte de",
      clue: "Pájaro oculto en esa velada (3)", answer: "AVE",
      why: "Está escondida en «es(A VE)lada»."
    },
    "charada" => {
      what: "Se pegan piezas una detrás de otra.",
      indicators: "con, y, más, junto a",
      clue: "Astro y cubo de juego forman un militar (7)", answer: "SOLDADO",
      why: "SOL + DADO."
    },
    "contenedor" => {
      what: "Una pieza va dentro de otra.",
      indicators: "dentro de, metido en, abraza, rodea",
      clue: "Ere metida en el lago da extenso (5)", answer: "LARGO",
      why: "LA(R)GO: la R va dentro de LAGO."
    },
    "inversion" => {
      what: "El material se lee al revés.",
      indicators: "al revés, de vuelta, que vuelve",
      clue: "Alas de vuelta: una habitación (4)", answer: "SALA",
      why: "ALAS leído al revés."
    },
    "supresion" => {
      what: "Se quita una letra del principio, del final o del medio.",
      indicators: "sin cabeza, decapitado, sin cola, sin corazón",
      clue: "Barco decapitado sirve para lanzar flechas (4)", answer: "ARCO",
      why: "BARCO sin su primera letra."
    },
    "homofono" => {
      what: "Una palabra que suena igual a otra (h muda, b/v, s/c/z, ll/y).",
      indicators: "se oye, suena, de oído",
      clue: "Suena como «vaya», pero es un cerco (5)", answer: "VALLA",
      why: "VAYA y VALLA se pronuncian igual."
    },
    "doble_definicion" => {
      what: "Dos definiciones de la misma palabra, sin indicador ni material.",
      indicators: "(ninguno)",
      clue: "Fruta o herramienta para pulir (4)", answer: "LIMA",
      why: "La lima es una fruta y también una herramienta."
    },
    "iniciales" => {
      what: "Se toman las primeras letras de palabras seguidas.",
      indicators: "al principio, cabezas de, iniciales de",
      clue: "Al principio, sus ojos lucen: es un astro (3)", answer: "SOL",
      why: "Primeras letras de Sus Ojos Lucen."
    },
    "finales" => {
      what: "Se toman las últimas letras de palabras seguidas.",
      indicators: "al final, colas de, finales de",
      clue: "Colas de besos, casa y papel: un condimento (3)", answer: "SAL",
      why: "Últimas letras de besoS, casA, papeL."
    },
    "sustitucion" => {
      what: "Se cambia una letra por otra.",
      indicators: "con otra cabeza, con otro final",
      clue: "Felino con otra cabeza nada en la laguna (4)", answer: "PATO",
      why: "GATO con la G cambiada por P."
    },
    "simbolos" => {
      what: "Abreviaturas: números romanos, puntos cardinales, elementos químicos, notas musicales.",
      indicators: "(según el símbolo)",
      clue: "Hierro y oxígeno: nada lindo (3)", answer: "FEO",
      why: "Fe (hierro) + O (oxígeno)."
    },
    "combinada" => {
      what: "Dos o más operaciones en el mismo enunciado.",
      indicators: "(los de cada operación)",
      clue: "Astro de vuelta junto a una A: una baldosa (4)", answer: "LOSA",
      why: "SOL al revés (LOS) + A."
    }
  }.freeze

  def cryptic_example(type)
    CRYPTIC_EXAMPLES[type.code]
  end
end
