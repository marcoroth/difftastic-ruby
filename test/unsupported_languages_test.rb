# frozen_string_literal: true

require_relative "test_helper"

class UnsupportedLanguagesTest < Minitest::Spec
	before do
		Difftastic::Differ.warned_methods.clear
	end

	{
		diff_elvish: "Elvish",
		diff_fsharp: "F#",
		diff_hack: "Hack",
		diff_hare: "Hare",
		diff_scss: "SCSS",
		diff_smali: "Smali",
	}.each do |method_name, language|
		it "#{method_name} warns once and still returns a diff" do
			differ = Difftastic::Differ.new(color: :never)
			output = nil

			_, first_warning = capture_io { output = differ.public_send(method_name, "a", "b") }
			_, second_warning = capture_io { differ.public_send(method_name, "a", "b") }

			assert_equal "1 a                          1 b", output
			assert_includes first_warning, "`#{method_name}` is deprecated"
			assert_includes first_warning, "no longer supports #{language}"
			assert_empty second_warning
		end
	end

	it "doesn't warn for supported languages" do
		_, warning = capture_io { Difftastic::Differ.new(color: :never).diff_css("a {}", "b {}") }

		assert_empty warning
	end
end
