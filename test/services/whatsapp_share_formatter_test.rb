require "test_helper"

class WhatsappShareFormatterTest < ActiveSupport::TestCase
  test "includes a play invitation and URL without revealing the answer" do
    game = games(:one)
    game.status = Game::STATUSES[:won]
    play_url = "http://localhost:3000/"

    message = WhatsappShareFormatter.format(game, play_url: play_url)

    assert_includes message, "¿Te animás a jugar también?"
    assert_includes message, play_url
    assert_not_includes message, game.cryptic.answer
  end
end
