require "test_helper"

class WikiControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(name: "Вики Пилот", email: "wiki-user@example.com", password: "password123", role: "pilot")
  end

  def teardown
    unstub_gemini
  end

  # Стаб класс-метода GeminiService.get_racing_advice (без мок-библиотек)
  def stub_gemini(answer)
    GeminiService.singleton_class.class_eval do
      unless method_defined?(:get_racing_advice_original)
        alias_method :get_racing_advice_original, :get_racing_advice
      end
      define_method(:get_racing_advice) { |_question| answer }
    end
  end

  def unstub_gemini
    GeminiService.singleton_class.class_eval do
      return unless method_defined?(:get_racing_advice_original)
      define_method(:get_racing_advice) { |question| get_racing_advice_original(question) }
      remove_method :get_racing_advice_original
    end
  rescue StandardError
    # повторный вызов после восстановления — безопасно игнорируем
  end

  test "should get index" do
    get wiki_url
    assert_response :success
  end

  test "knowledge base pages render" do
    %w[flags preparation trajectories].each do |slug|
      get wiki_knowledge_url(slug)
      assert_response :success
      assert_select "h1"
    end
  end

  test "knowledge base is constrained to known slugs" do
    assert_raises(ActionController::UrlGenerationError) do
      get wiki_knowledge_url("hacking")
    end
  end

  test "ask saves conversation for logged-in user" do
    post login_url, params: { email: @user.email, password: "password123" }

    stub_gemini("Ответ на вопрос о торможении.")
    post wiki_ask_url, params: { question: "Как тормозить в шпильке?" }
    assert_response :success

    conversation = WikiConversation.last
    assert_not_nil conversation
    assert_equal @user.id, conversation.user_id
    assert_equal "Как тормозить в шпильке?", conversation.question
    assert_equal "Ответ на вопрос о торможении.", conversation.answer
  end

  test "rate limit blocks after 10 questions per window" do
    post login_url, params: { email: @user.email, password: "password123" }

    stub_gemini("Ответ.")
    10.times do
      post wiki_ask_url, params: { question: "Вопрос #{rand(1000)}" }
      assert_response :success
    end

    post wiki_ask_url, params: { question: "Одиннадцатый вопрос" }
    assert_response :too_many_requests
    json = JSON.parse(response.body)
    assert_match /Слишком много вопросов/, json["error"]
  end

  test "index shows own recent conversations" do
    WikiConversation.create!(user: @user, question: "Мой прошлый вопрос", answer: "Мой прошлый ответ")
    post login_url, params: { email: @user.email, password: "password123" }
    get wiki_url
    assert_response :success
    assert_includes response.body, "Мой прошлый вопрос"
  end
end
