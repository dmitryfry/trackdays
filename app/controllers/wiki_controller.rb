class WikiController < ApplicationController
  KB_SECTIONS = %w[flags preparation trajectories].freeze

  def index
    @recent_conversations = recent_conversations.limit(5)
  end

  def knowledge
    render "wiki/knowledge/#{params[:slug]}"
  end

  def ask
    question = extract_question

    if question.blank?
      render json: { error: 'Вопрос не может быть пустым' }, status: :bad_request
      return
    end

    if WikiConversation.rate_limited?(user: current_user, ip: request.remote_ip)
      render json: { error: "Слишком много вопросов подряд — попробуйте через несколько минут." },
             status: :too_many_requests
      return
    end

    begin
      answer = GeminiService.get_racing_advice(question)
    rescue GeminiService::Unavailable => e
      render json: { error: e.message }, status: :service_unavailable
      return
    end

    WikiConversation.create!(user: current_user, ip_address: request.remote_ip, question: question, answer: answer)
    render json: { answer: answer }
  end

  private

  # JSON-тело уже разобрано в params. Запасной разбор не должен ронять экшен,
  # если пришло пустое или не-JSON тело формы.
  def extract_question
    value = params[:question]
    return value if value.present?

    raw = request.raw_post.to_s
    return if raw.blank?

    parsed = JSON.parse(raw)
    parsed.is_a?(Hash) ? parsed["question"] : nil
  rescue JSON::ParserError
    nil
  end

  # История видна самому пользователю; для гостей — по их IP
  def recent_conversations
    if logged_in?
      WikiConversation.where(user_id: current_user.id).order(created_at: :desc)
    else
      WikiConversation.where(ip_address: request.remote_ip).order(created_at: :desc)
    end
  end
end
