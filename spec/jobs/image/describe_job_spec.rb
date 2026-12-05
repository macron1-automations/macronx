require 'rails_helper'

RSpec.describe Image::DescribeJob, type: :job do
  let!(:tag) { create(:tag, name: 'research') }
  let!(:workflow) { create(:workflow, tag: tag) }
  let(:inbox) { create(:inbox, tag: tag) }

  let(:context) { instance_double(RubyLLM::Context) }
  let(:chat) { instance_double(RubyLLM::Chat) }
  let(:message) { instance_double(RubyLLM::Message, content: 'A screenshot of a terminal window.') }

  before do
    allow(RubyLLM).to receive(:context).and_return(context)
    allow(context).to receive(:chat).and_return(chat)
    allow(chat).to receive(:ask).and_return(message)
  end

  def attach_image(filename: 'photo.png', content_type: 'image/png')
    inbox.attachments.attach(
      io: StringIO.new("\x89PNG\r\n\x1a\n"),
      filename: filename,
      content_type: content_type
    )
  end

  describe '#perform' do
    it 'returns without error when inbox does not exist' do
      expect { described_class.perform_now(0) }.not_to raise_error
      expect(RubyLLM).not_to have_received(:context)
    end

    it 'does nothing when inbox has no image attachments' do
      inbox.attachments.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.txt')),
        filename: 'notes.txt',
        content_type: 'text/plain'
      )

      described_class.perform_now(inbox.id)

      expect(RubyLLM).not_to have_received(:context)
      expect(inbox.reload.metadata).not_to have_key('vision_response')
    end

    context 'with a supported image attachment' do
      before { attach_image }

      it 'uses the default vision prompt when workflow vision_prompt is blank' do
        described_class.perform_now(inbox.id)

        expect(chat).to have_received(:ask).with(
          Image::DescribeJob::DEFAULT_VISION_PROMPT,
          with: inbox.attachments.first
        )
        expect(inbox.reload.metadata['vision_response']).to eq('A screenshot of a terminal window.')
      end

      it 'uses the workflow vision_prompt when configured' do
        workflow.update!(vision_prompt: 'Extract all text from this receipt.')

        described_class.perform_now(inbox.id)

        expect(chat).to have_received(:ask).with(
          'Extract all text from this receipt.',
          with: inbox.attachments.first
        )
        expect(inbox.reload.metadata['vision_response']).to eq('A screenshot of a terminal window.')
      end

      it 'uses VISION_MODEL and VISION_API_BASE from environment' do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:[]).with('VISION_API_BASE').and_return('http://100.96.219.81:1143/v1')
        allow(ENV).to receive(:fetch).with('VISION_MODEL', Image::DescribeJob::DEFAULT_VISION_MODEL).and_return('qwen3.5:9b')

        config = RubyLLM.config.dup
        allow(RubyLLM).to receive(:context) do |&block|
          block.call(config)
          context
        end

        described_class.perform_now(inbox.id)

        expect(config.ollama_api_base).to eq('http://100.96.219.81:1143/v1')
        expect(context).to have_received(:chat).with(
          model: 'qwen3.5:9b',
          provider: :ollama,
          assume_model_exists: true
        )
      end
    end

    context 'with multiple image attachments' do
      before do
        attach_image(filename: 'first.png', content_type: 'image/png')
        attach_image(filename: 'second.jpg', content_type: 'image/jpeg')
      end

      it 'only processes the first supported image attachment' do
        described_class.perform_now(inbox.id)

        expect(chat).to have_received(:ask).with(
          Image::DescribeJob::DEFAULT_VISION_PROMPT,
          with: inbox.attachments.first
        ).once
      end
    end
  end
end
