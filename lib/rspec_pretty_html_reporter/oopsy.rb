require 'rbconfig'
require 'rspec/core/formatters/base_formatter'
require 'rouge'

class RspecPrettyHtmlReporter
  class Oopsy
    attr_reader :klass, :message, :backtrace, :highlighted_source, :explanation, :backtrace_message

    def initialize(example, file_path)
      @example = example
      @exception = @example.exception
      @file_path = file_path
      unless @exception.nil?
        @klass = @exception.class
        @message = @exception.message.encode('utf-8')
        @backtrace = @exception.backtrace
        @backtrace_message = formatted_backtrace(@example, @exception)
        @highlighted_source = process_source
        @explanation = process_message
      end
    end

    private

    def os
      @os ||= begin
                host_os = RbConfig::CONFIG['host_os']
                case host_os
                when /mswin|msys|mingw|cygwin|bccwin|wince|emc/
                  :windows
                when /darwin|mac os/
                  :macosx
                when /linux/
                  :linux
                when /solaris|bsd/
                  :unix
                else
                  raise StandardError, "unknown os: #{host_os.inspect}"
                end
              end
    end

    def formatted_backtrace(example, exception)
      # To avoid an error in format_backtrace. RSpec's version below v3.5 will throw exception.
      return [] unless example

      formatter = RSpec.configuration.backtrace_formatter
      formatter.format_backtrace(exception.backtrace, example.metadata)
    end

    def process_source
      return '' if @backtrace_message.empty?

      data = @backtrace_message.first.split(':')
      if os == :windows
        file_path = "#{data[0]}:#{data[1]}"
        line_number = data[2].to_i
      else
        file_path = data.first
        line_number = data[1].to_i
      end

      # A backtrace can point at a file that has been deleted, moved, or belongs to a gem, or at a
      # line past its end. The report keeps going without a source block in those cases.
      lines = source_lines(file_path)
      return '' if lines.nil? || line_number < 1 || line_number > lines.size

      start_line = [line_number - 2, 0].max
      end_line = line_number + 3
      source = lines[start_line..end_line].join('').sub(lines[line_number - 1].chomp, "--->#{lines[line_number - 1].chomp}")
      formatter = Rouge::Formatters::HTMLTable.new(
        Rouge::Formatters::HTML.new,
        start_line: start_line + 1
      )
      lexer = Rouge::Lexers::Ruby.new
      original_format = %(<div class="highlight"><pre class="highlight"><code>#{formatter.format(lexer.lex(source.encode('utf-8')))}</code></pre></div>)
      original_format.gsub!(/<table class="rouge-table">/, '<table class="rouge-table" style="width:100%">')
    end

    # A gem path, and a file deleted after the run, both raise here; neither should stop the report.
    def source_lines(path)
      File.readlines(path)
    rescue SystemCallError, TypeError
      nil
    end

    def process_message
      formatter = Rouge::Formatters::HTML.new
      lexer = Rouge::Lexers::Ruby.new
      %(<div class="highlight"><pre class="highlight pl-3"><code>#{formatter.format(lexer.lex(@message))}</code></pre></div>)
    end
  end
end
