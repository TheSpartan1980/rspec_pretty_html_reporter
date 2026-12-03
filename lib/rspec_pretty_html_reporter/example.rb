require 'rspec_pretty_html_reporter/oopsy'

class RspecPrettyHtmlReporter
  # Processes the array of example information for all of the example group that has been run
  class Example
    def self.load_spec_comments!(examples)
      examples.group_by(&:file_path).each do |file_path, file_examples|
        lines = source_lines(file_path)
        next if lines.nil?

        file_examples.zip(file_examples.rotate).each do |ex, next_ex|
          lexically_next = next_ex &&
                           next_ex.file_path == ex.file_path &&
                           next_ex.metadata[:line_number] > ex.metadata[:line_number]
          start_line_idx = [ex.metadata[:line_number] - 1, 0].max
          next_start_idx = (lexically_next ? next_ex.metadata[:line_number] : lines.size) - 1
          spec_lines = (lines[start_line_idx...next_start_idx] || []).select { |l| l.match(/#->/) }
          ex.set_spec(spec_lines.join) unless spec_lines.empty?
        end
      end
    end

    # A spec file can be missing from the machine that renders the report, for example a gem spec or a
    # file deleted after the run. There is no comment to find, and that must not stop the report.
    def self.source_lines(path)
      return nil if path.nil?

      File.readlines(path)
    rescue SystemCallError
      nil
    end
    private_class_method :source_lines

    attr_reader :example_group, :description, :full_description, :run_time, :duration, :status, :exception, :file_path,
                :metadata, :spec, :screenshots, :screenrecord, :failed_screenshot

    def initialize(example)
      @example_group = example.example_group.to_s
      @description = example.description
      @full_description = example.full_description
      @execution_result = example.execution_result
      @run_time = (@execution_result.run_time).round(5)
      @duration = @execution_result.run_time.to_fs(:rounded, precision: 5)
      @status = @execution_result.status.to_s
      @metadata = example.metadata
      @file_path = @metadata[:file_path]
      @exception = Oopsy.new(example, @file_path)
      @spec = nil
      @screenshots = @metadata[:screenshots]
      @screenrecord = @metadata[:screenrecord]
      @failed_screenshot = @metadata[:failed_screenshot]
    end

    def example_title
      title_arr = @example_group.to_s.split('::') - %w[RSpec ExampleGroups]
      title_arr.push @description

      title_arr.join(' → ')
    end

    def has_exception?
      !@exception.klass.nil?
    end

    def has_spec?
      !@spec.nil?
    end

    def has_screenshots?
      !@screenshots.nil? && !@screenshots.empty?
    end

    def has_screenrecord?
      !@screenrecord.nil?
    end

    def has_failed_screenshot?
      !@failed_screenshot.nil?
    end

    def set_spec(spec_text)
      formatter = Rouge::Formatters::HTML.new
      lexer = Rouge::Lexers::Gherkin.new
      @spec = %(<div class="highlight"><pre class="highlight"><code>#{formatter.format(lexer.lex(spec_text.gsub('#->', '')))}</code></pre></div>)
    end

    def klass(prefix = 'badge-')
      class_map = { passed: "#{prefix}success", failed: "#{prefix}danger", pending: "#{prefix}warning" }
      class_map[@status.to_sym]
    end
  end
end
