# frozen_string_literal: true

class Difftastic::Differ
	DEFAULT_TAB_WIDTH = 2
	DEFAULT_MAX_DEPTH = 5
	DEFAULT_MAX_ITEMS = 10
	DEFAULT_MAX_DEPTH_CAP = 20
	DEFAULT_MAX_ITEMS_CAP = 50
	MAX_DEPTH_INCREMENT = 5
	MAX_ITEMS_INCREMENT = 10
	DIFF_UNAVAILABLE_MESSAGE = "[Diff unavailable: exceeded depth/size display limits]"

	@warned_methods = Set.new

	class << self
		attr_reader :warned_methods
	end

	def initialize(background: nil, color: nil, syntax_highlight: nil, context: nil, width: nil, tab_width: nil, parse_error_limit: nil, underline_highlights: true, left_label: nil, right_label: nil, display: "side-by-side-show-both", max_depth: nil, max_items: nil, max_depth_cap: nil, max_items_cap: nil, max_depth_increment: nil, max_items_increment: nil)
		@show_paths = false
		@background = background => :dark | :light | nil
		@color = color => :always | :never | :auto | nil
		@syntax_highlight = syntax_highlight => :on | :off | nil
		@context = context => Integer | nil
		@width = width => Integer | nil
		@tab_width = tab_width => Integer | nil
		@parse_error_limit = parse_error_limit => Integer | nil
		@underline_highlights = underline_highlights => true | false
		@left_label = left_label => String | nil
		@right_label = right_label => String | nil
		@display = display
		@max_depth = max_depth => Integer | nil
		@max_items = max_items => Integer | nil
		@max_depth_cap = max_depth_cap => Integer | nil
		@max_items_cap = max_items_cap => Integer | nil
		@max_depth_increment = max_depth_increment => Integer | nil
		@max_items_increment = max_items_increment => Integer | nil
	end

	def diff_objects(old, new)
		tab_width = @tab_width || DEFAULT_TAB_WIDTH
		max_depth = @max_depth || DEFAULT_MAX_DEPTH
		max_items = @max_items || DEFAULT_MAX_ITEMS
		max_depth_cap = @max_depth_cap || DEFAULT_MAX_DEPTH_CAP
		max_items_cap = @max_items_cap || DEFAULT_MAX_ITEMS_CAP
		max_depth_increment = @max_depth_increment || MAX_DEPTH_INCREMENT
		max_items_increment = @max_items_increment || MAX_ITEMS_INCREMENT

		loop do
			old_string = Difftastic.pretty(old, tab_width:, max_depth:, max_items:)
			new_string = Difftastic.pretty(new, tab_width:, max_depth:, max_items:)

			if old_string != new_string
				return diff_strings(old_string, new_string, file_extension: "rb")
			end

			next_max_depth = raise_limit(max_depth, by: max_depth_increment, cap: max_depth_cap)
			next_max_items = raise_limit(max_items, by: max_items_increment, cap: max_items_cap)

			if next_max_depth == max_depth && next_max_items == max_items
				# Nothing was truncated if higher limits don't reveal anything new.
				if old_string == Difftastic.pretty(old, tab_width:, max_depth: max_depth + 1, max_items: max_items + 1)
					return diff_strings(old_string, new_string, file_extension: "rb")
				end

				return DIFF_UNAVAILABLE_MESSAGE
			end

			max_depth = next_max_depth
			max_items = next_max_items
		end
	end

	def diff_ada(old, new)
		diff_strings(old, new, file_extension: "ada")
	end

	def diff_apex(old, new)
		diff_strings(old, new, file_extension: "apex")
	end

	def diff_bash(old, new)
		diff_strings(old, new, file_extension: "sh")
	end

	def diff_c(old, new)
		diff_strings(old, new, file_extension: "c")
	end

	def diff_cpp(old, new)
		diff_strings(old, new, file_extension: "cpp")
	end

	def diff_csharp(old, new)
		diff_strings(old, new, file_extension: "cs")
	end

	def diff_clojure(old, new)
		diff_strings(old, new, file_extension: "clj")
	end

	def diff_cmake(old, new)
		diff_strings(old, new, file_extension: "cmake")
	end

	def diff_commonlisp(old, new)
		diff_strings(old, new, file_extension: "lisp")
	end

	def diff_dart(old, new)
		diff_strings(old, new, file_extension: "dart")
	end

	def diff_devicetree(old, new)
		diff_strings(old, new, file_extension: "dts")
	end

	def diff_elixir(old, new)
		diff_strings(old, new, file_extension: "ex")
	end

	def diff_elm(old, new)
		diff_strings(old, new, file_extension: "elm")
	end

	def diff_elvish(old, new)
		warn_unsupported_language(:diff_elvish, "Elvish")
		diff_strings(old, new, file_extension: "elv")
	end

	def diff_erlang(old, new)
		diff_strings(old, new, file_extension: "erl")
	end

	def diff_elisp(old, new)
		diff_strings(old, new, file_extension: "el")
	end

	def diff_fsharp(old, new)
		warn_unsupported_language(:diff_fsharp, "F#")
		diff_strings(old, new, file_extension: "fs")
	end

	def diff_gleam(old, new)
		diff_strings(old, new, file_extension: "gleam")
	end

	def diff_go(old, new)
		diff_strings(old, new, file_extension: "go")
	end

	def diff_hack(old, new)
		warn_unsupported_language(:diff_hack, "Hack")
		diff_strings(old, new, file_extension: "hack")
	end

	def diff_hare(old, new)
		warn_unsupported_language(:diff_hare, "Hare")
		diff_strings(old, new, file_extension: "ha")
	end

	def diff_haskell(old, new)
		diff_strings(old, new, file_extension: "hs")
	end

	def diff_janet(old, new)
		diff_strings(old, new, file_extension: "janet")
	end

	def diff_java(old, new)
		diff_strings(old, new, file_extension: "java")
	end

	def diff_javascript(old, new)
		diff_strings(old, new, file_extension: "js")
	end

	def diff_jsx(old, new)
		diff_strings(old, new, file_extension: "jsx")
	end

	def diff_julia(old, new)
		diff_strings(old, new, file_extension: "jl")
	end

	def diff_kotlin(old, new)
		diff_strings(old, new, file_extension: "kt")
	end

	def diff_lua(old, new)
		diff_strings(old, new, file_extension: "lua")
	end

	def diff_make(old, new)
		diff_strings(old, new, file_extension: "mk")
	end

	def diff_nix(old, new)
		diff_strings(old, new, file_extension: "nix")
	end

	def diff_objc(old, new)
		diff_strings(old, new, file_extension: "m")
	end

	def diff_ocaml(old, new)
		diff_strings(old, new, file_extension: "ml")
	end

	def diff_perl(old, new)
		diff_strings(old, new, file_extension: "pl")
	end

	def diff_php(old, new)
		diff_strings(old, new, file_extension: "php")
	end

	def diff_python(old, new)
		diff_strings(old, new, file_extension: "py")
	end

	def diff_qml(old, new)
		diff_strings(old, new, file_extension: "qml")
	end

	def diff_r(old, new)
		diff_strings(old, new, file_extension: "r")
	end

	def diff_racket(old, new)
		diff_strings(old, new, file_extension: "rkt")
	end

	def diff_ruby(old, new)
		diff_strings(old, new, file_extension: "rb")
	end

	def diff_rust(old, new)
		diff_strings(old, new, file_extension: "rs")
	end

	def diff_scala(old, new)
		diff_strings(old, new, file_extension: "scala")
	end

	def diff_scheme(old, new)
		diff_strings(old, new, file_extension: "scm")
	end

	def diff_smali(old, new)
		warn_unsupported_language(:diff_smali, "Smali")
		diff_strings(old, new, file_extension: "smali")
	end

	def diff_solidity(old, new)
		diff_strings(old, new, file_extension: "sol")
	end

	def diff_sql(old, new)
		diff_strings(old, new, file_extension: "sql")
	end

	def diff_swift(old, new)
		diff_strings(old, new, file_extension: "swift")
	end

	def diff_typescript(old, new)
		diff_strings(old, new, file_extension: "ts")
	end

	def diff_tsx(old, new)
		diff_strings(old, new, file_extension: "tsx")
	end

	def diff_vhdl(old, new)
		diff_strings(old, new, file_extension: "vhdl")
	end

	def diff_zig(old, new)
		diff_strings(old, new, file_extension: "zig")
	end

	def diff_css(old, new)
		diff_strings(old, new, file_extension: "css")
	end

	def diff_hcl(old, new)
		diff_strings(old, new, file_extension: "hcl")
	end

	def diff_html(old, new)
		diff_strings(old, new, file_extension: "html")
	end

	def diff_json(old, new)
		diff_strings(old, new, file_extension: "json")
	end

	def diff_latex(old, new)
		diff_strings(old, new, file_extension: "tex")
	end

	def diff_newick(old, new)
		diff_strings(old, new, file_extension: "newick")
	end

	def diff_scss(old, new)
		warn_unsupported_language(:diff_scss, "SCSS")
		diff_strings(old, new, file_extension: "scss")
	end

	def diff_toml(old, new)
		diff_strings(old, new, file_extension: "toml")
	end

	def diff_xml(old, new)
		diff_strings(old, new, file_extension: "xml")
	end

	def diff_yaml(old, new)
		diff_strings(old, new, file_extension: "yaml")
	end

	def diff_strings(old, new, file_extension: nil)
		old_file = Tempfile.new(["old", ".#{file_extension}"])
		new_file = Tempfile.new(["new", ".#{file_extension}"])

		old_file.write(old)
		new_file.write(new)

		old_file.close
		new_file.close

		run_diff(old_file, new_file, env: env_without_git)
	ensure
		old_file.unlink
		new_file.unlink
	end

	def diff_files(old_file, new_file)
		run_diff(old_file, new_file)
	end

	private def run_diff(old_file, new_file, env: {})
		options = [
			(file_to_path(old_file)),
			(file_to_path(new_file)),
			("--color=#{@color}" if @color),
			("--context=#{@context}" if @context),
			("--background=#{@background}" if @background),
			("--syntax-highlight=#{@syntax_highlight}" if @syntax_highlight),
			("--tab-width=#{@tab_width}" if @tab_width),
			("--display=#{@display}" if @display),
			("--width=#{@width}" if @width),
		].compact

		result = Difftastic.capture(*options, env:).lstrip.sub(/\n{2}\z/, "")

		unless @show_paths
			new_line_index = (result.index("\n") || 0) + 1
			result = result.byteslice(new_line_index, result.bytesize - new_line_index)
		end

		if @left_label || @right_label
			# Get the first content line to calculate offset
			offset_line = @show_paths ? 1 : 0
			first_line = result.split("\n")[offset_line]

			# Calculate padding needed between labels
			offset = right_label_offset(first_line)

			left_part = if @left_label
				Difftastic::ANSI.red(@left_label.to_s.ljust(offset))
			else
				" " * offset
			end

			right_part = if @right_label
				Difftastic::ANSI.green(@right_label.to_s)
			else
				""
			end

			# Insert formatted labels at the top
			result = "#{left_part}#{right_part}#{Difftastic::ANSI.reset}\n#{result}"
		end

		# Removed due to inconsistencies in the original output. Need to improve the pattern matching.
		# if @underline_highlights
		# 	result.gsub!(/\e\[([0-9;]*)m/) {
		# 		codes = $1
		# 		if codes =~ /9[12];1|1;9[12]/ # Matches 91;1, 92;1, 1;91, or 1;92
		# 			"\e[#{codes};4m"
		# 		else
		# 			"\e[#{codes}m"
		# 		end
		# 	}
		# end

		result
	end

	private def env_without_git
		return {} if ENV["DIFFTASTIC_INSTALL_DIR"]

		{ "PATH" => File::NULL }
	end

	private def warn_unsupported_language(method_name, language)
		return unless Difftastic::Differ.warned_methods.add?(method_name)

		warn "`#{method_name}` is deprecated and will be removed in a future version. difftastic #{Difftastic::Upstream::VERSION} no longer supports #{language}, so the input is compared as plain text.", uplevel: 2
	end

	private def raise_limit(limit, by:, cap:)
		(limit + by).clamp(limit, [limit, cap].max)
	end

	private def right_label_offset(line)
		tab_width = @tab_width || DEFAULT_TAB_WIDTH
		stripped_line = ::Difftastic::ANSI.strip_formatting(line)
		_lhs, rhs = stripped_line.split(/\s{#{tab_width},}/, 2)

		index = stripped_line.index("#{' ' * tab_width}#{rhs}")
		index = @width / 2 if @width && index.nil?
		index = 0 if index.nil?

		offset = index + tab_width
		minimum_offset = 29

		[minimum_offset, offset].max
	end

	private def file_to_path(file)
		return file if file.is_a?(String)
		return file.path if file.is_a?(File)
		return file.path if file.is_a?(Tempfile)
		return file.to_s if file.is_a?(Pathname) # just to be explicit

		file.to_s
	end
end
