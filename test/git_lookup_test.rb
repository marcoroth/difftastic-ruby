# frozen_string_literal: true

require_relative "test_helper"
require "tmpdir"

class GitLookupTest < Minitest::Spec
	def with_env(values)
		original = values.to_h { |key, _| [key, ENV[key]] }
		ENV.update(values)
		yield
	ensure
		ENV.update(original)
	end

	def write_script(path, content)
		File.write(path, content)
		File.chmod(0o755, path)
	end

	def git_called?
		Dir.mktmpdir do |dir|
			log = File.join(dir, "called")
			write_script(File.join(dir, "git"), "#!/bin/sh\ntouch '#{log}'\n")

			with_env("PATH" => "#{dir}:#{ENV['PATH']}") { yield dir }

			File.exist?(log)
		end
	end

	let(:differ) { Difftastic::Differ.new(color: :never, tab_width: 2) }

	it "diff_strings does not run git" do
		output = nil
		called = git_called? { output = differ.diff_strings("A", "B") }

		refute called
		assert_equal "1 A                          1 B", output
	end

	it "diff_strings does not run a git in the current directory" do
		called = git_called? do |dir|
			Dir.chdir(dir) { differ.diff_strings("A", "B") }
		end

		refute called
	end

	it "diff_files still runs git, so git attributes are respected" do
		called = git_called? do |dir|
			old_file = File.join(dir, "old.txt")
			new_file = File.join(dir, "new.txt")
			File.write(old_file, "A")
			File.write(new_file, "B")

			differ.diff_files(old_file, new_file)
		end

		assert called
	end

	it "diff_strings keeps PATH for a custom difft" do
		executable = Difftastic.executable

		Dir.mktmpdir do |dir|
			write_script(File.join(dir, "difft"), "#!/usr/bin/env sh\nexec '#{executable}' \"$@\"\n")

			with_env("DIFFTASTIC_INSTALL_DIR" => dir) do
				output = nil
				capture_io { output = differ.diff_strings("A", "B") }

				assert_equal "1 A                          1 B", output
			end
		end
	end
end
