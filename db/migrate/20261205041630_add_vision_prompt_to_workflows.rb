class AddVisionPromptToWorkflows < ActiveRecord::Migration[8.1]
  def change
    add_column :workflows, :vision_prompt, :text
  end
end
