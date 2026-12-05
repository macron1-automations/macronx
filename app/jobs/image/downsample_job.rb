module Image
  class DownsampleJob < ApplicationJob
    queue_as :default

    MAX_DIMENSION = 1280
    QUALITY = 85

    def perform(inbox_id)
      inbox = Inbox.find_by(id: inbox_id)
      return if inbox.nil?

      inbox.attachments.select { |a| supported_image?(a) }.each do |attachment|
        downsample_if_oversized(inbox, attachment)
      end
    end

    private

    def downsample_if_oversized(inbox, attachment)
      ext = File.extname(attachment.filename.to_s)
      input_path = download_to_tempfile(attachment, ext)
      image = MiniMagick::Image.new(input_path.path)
      return unless image.width > MAX_DIMENSION || image.height > MAX_DIMENSION

      output_path = Tempfile.new([ "downsampled", ext ])
      image.resize("#{MAX_DIMENSION}x#{MAX_DIMENSION}>")
      image.quality(QUALITY)
      image.write(output_path.path)

      filename = attachment.filename.to_s
      content_type = attachment.content_type
      attachment.purge

      File.open(output_path.path, "rb") do |io|
        inbox.attachments.attach(io: io, filename: filename, content_type: content_type)
      end
    ensure
      input_path&.close!
      output_path&.close!
    end

    def download_to_tempfile(attachment, ext)
      tempfile = Tempfile.new([ "downsample_input", ext ])
      tempfile.binmode
      tempfile.write(attachment.download)
      tempfile.rewind
      tempfile
    end

    def supported_image?(attachment)
      Workflows::Runner::SUPPORTED_IMAGE_TYPES.include?(attachment.content_type)
    end
  end
end
