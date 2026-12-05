require "test_helper"

class CrypticTest < ActiveSupport::TestCase
    test "rejects an enumeration that does not match the answer length" do
    cryptic = cryptics(:toro)
    cryptic.enumeration = "(3)"

    assert_not cryptic.valid?
    assert cryptic.errors[:enumeration].any?
  end
    test "accepts enumeration when answer has spaces and a decomposed accent" do
    cryptic = cryptics(:toro)
    cryptic.answer = "TO\u0301 RO"
    cryptic.enumeration = "(4)"

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end
    test "rejects a definition that does not appear in the clue" do
    cryptic = cryptics(:toro)
    cryptic.definitions = [ "missing definition" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:definitions].any?
  end

  test "rejects an indicator that does not appear in the clue" do
    cryptic = cryptics(:toro)
    cryptic.indicators = [ "missing indicator" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:indicators].any?
  end

  test "rejects material that does not appear in the clue" do
    cryptic = cryptics(:toro)
    cryptic.material = [ "missing material" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end
    test "accepts a double definition with exactly two definitions and no indicators" do
    cryptic = double_definition_cryptic

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end

  test "rejects a double definition with fewer than two definitions" do
    cryptic = double_definition_cryptic
    cryptic.definitions = [ "Pato rosado" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:definitions].any?
  end

  test "rejects a double definition with indicators" do
    cryptic = double_definition_cryptic
    cryptic.indicators = [ "esconde" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:indicators].any?
  end

    test "rejects a double definition with more than two definitions" do
      cryptic = double_definition_cryptic
      cryptic.definitions = [ "Pato rosado", "esconde", "un animal de las corridas" ]

      assert_not cryptic.valid?
      assert cryptic.errors[:definitions].any?
  end

    test "accepts an oculta answer across material fragments ignoring case and accents" do
    cryptic = cryptics(:toro)
    cryptic.answer = "TÓRO"
    cryptic.material = [ "Pato", "rosado" ]

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end

  test "rejects an oculta answer absent from material" do
    cryptic = cryptics(:toro)
    cryptic.material = [ "Pato" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end

  test "keeps Ñ distinct from N when checking an oculta answer" do
    cryptic = cryptics(:toro)
    cryptic.clue = "La ÑATA esconde el misterio"
    cryptic.answer = "NATA"
    cryptic.enumeration = "(4)"
    cryptic.definitions = []
    cryptic.indicators = [ "esconde" ]
    cryptic.material = [ "ÑATA" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end
    test "accepts an anagram with matching letters ignoring case, accents, and spaces" do
    cryptic = cryptics(:camisa)
    cryptic.answer = "CÁMISA"
    cryptic.clue = "mi casa reordenada da una prenda"
    cryptic.material = [ "mi casa" ]
    cryptic.indicators = [ "reordenada" ]

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end

  test "rejects an anagram with incorrect letter frequencies" do
    cryptic = cryptics(:camisa)
    cryptic.clue = "CAMISS reordenado da una prenda"
    cryptic.material = [ "CAMISS" ]
    cryptic.indicators = [ "reordenado" ]

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end
    test "accepts initials that form the answer in order" do
    cryptic = cryptic_for_word_order(
      "iniciales",
      "Montañas Altas Tienen Estrellas",
      "MATE"
    )

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end

  test "rejects initials that do not form the answer" do
    cryptic = cryptic_for_word_order(
      "iniciales",
      "Montañas Altas Tienen Ríos",
      "MATE"
    )

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end

  test "accepts final letters that form the answer in order" do
    cryptic = cryptic_for_word_order(
      "finales",
      "álbum casa robot café",
      "MATE"
    )

    assert cryptic.valid?, cryptic.errors.full_messages.join(", ")
  end

  test "rejects final letters that do not form the answer" do
    cryptic = cryptic_for_word_order(
      "finales",
      "álbum casa robot árbol",
      "MATE"
    )

    assert_not cryptic.valid?
    assert cryptic.errors[:material].any?
  end
    private

  def double_definition_cryptic
    cryptic = cryptics(:toro)
    cryptic.cryptic_type = CrypticType.new(
      code: "doble_definicion",
      name: "Doble definición",
      points: 100
    )
    cryptic.definitions = [ "Pato rosado", "un animal de las corridas" ]
    cryptic.indicators = []
    cryptic
  end
    def cryptic_for_word_order(type_code, clue, answer)
    cryptic = cryptics(:toro)
    cryptic.cryptic_type = CrypticType.new(
      code: type_code,
      name: type_code,
      points: 100
    )
    cryptic.clue = clue
    cryptic.definitions = []
    cryptic.indicators = []
    cryptic.material = [ clue ]
    cryptic.answer = answer
    cryptic.enumeration = "(#{answer.length})"
    cryptic
  end
end
