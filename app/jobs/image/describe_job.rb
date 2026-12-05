module Image
  class DescribeJob < ApplicationJob
    queue_as :default

    DEFAULT_VISION_PROMPT = "Describe this image in detail, including any visible text."
    DEFAULT_VISION_MODEL = "qwen3.5:9b"

    def perform(inbox_id)
      inbox = Inbox.find_by(id: inbox_id)
      return if inbox.nil?

      image = inbox.attachments.detect { |a| Workflows::Runner::SUPPORTED_IMAGE_TYPES.include?(a.content_type) }
      return if image.nil?

      prompt = inbox.actionable_workflow&.vision_prompt.presence || DEFAULT_VISION_PROMPT
      response = vision_chat.ask(prompt, with: image)
      return if response.content.blank?

      inbox.update_column(:metadata, (inbox.metadata || {}).merge("vision_response" => response.content))
    end

    private

    def vision_chat
      vision_context.chat(
        model: vision_model,
        provider: :ollama,
        assume_model_exists: true
      )
    end

    def vision_context
      RubyLLM.context do |config|
        config.ollama_api_base = vision_api_base if vision_api_base.present?
        config.ollama_api_key = ENV["VISION_API_KEY"] if ENV["VISION_API_KEY"].present?
      end
    end

    def vision_api_base
      base = ENV["VISION_API_BASE"].presence
      return nil if base.nil?

      base.end_with?("/v1") ? base : "#{base.chomp('/')}/v1"
    end

    def vision_model
      ENV.fetch("VISION_MODEL", DEFAULT_VISION_MODEL)
    end
  end
end
