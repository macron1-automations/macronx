require 'rails_helper'

RSpec.describe Image::DownsampleJob, type: :job do
  let!(:tag) { create(:tag, name: 'research') }
  let!(:workflow) { create(:workflow, tag: tag) }
  let(:inbox) { create(:inbox, tag: tag) }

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
    end

    it 'skips non-image attachments' do
      inbox.attachments.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.txt')),
        filename: 'notes.txt',
        content_type: 'text/plain'
      )

      expect(MiniMagick::Image).not_to receive(:new)
      described_class.perform_now(inbox.id)
    end

    it 'leaves images within MAX_DIMENSION untouched' do
      attach_image
      mini_image = double(MiniMagick::Image, width: 1024, height: 768)
      allow(MiniMagick::Image).to receive(:new).and_return(mini_image)
      expect(mini_image).not_to receive(:resize)

      described_class.perform_now(inbox.id)
    end

    it 'downsamples oversized images and replaces the attachment' do
      attach_image(filename: 'large.png', content_type: 'image/png')
      original_blob_id = inbox.attachments.first.blob_id

      mini_image = double(MiniMagick::Image, width: 3000, height: 2000)
      allow(MiniMagick::Image).to receive(:new).and_return(mini_image)
      expect(mini_image).to receive(:resize).with('1280x1280>')
      expect(mini_image).to receive(:quality).with(85)
      expect(mini_image).to receive(:write) do |path|
        File.binwrite(path, 'resized-jpeg-bytes')
      end

      described_class.perform_now(inbox.id)

      inbox.reload
      expect(inbox.attachments.count).to eq(1)
      expect(inbox.attachments.first.blob_id).not_to eq(original_blob_id)
      expect(inbox.attachments.first.filename.to_s).to eq('large.png')
      expect(inbox.attachments.first.content_type).to eq('image/png')
    end
  end
end
