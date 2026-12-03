# frozen_string_literal: true

require_relative 'spec_helper'

# A stand-in for RspecPrettyHtmlReporter::Example, so the template can be rendered without a run.
class MediaExample
  attr_reader :screenshots, :screenrecord, :failed_screenshot, :exception

  def initialize
    @screenshots = [{ path: './screenshots/one "quoted" & <b>.png',
                      caption: 'Caption <b>bold</b> & more' }]
    @screenrecord = './screenrecords/clip "one" & <b>.mp4'
    @failed_screenshot = './screenshots/fail "one" & <b>.png'
    @exception = Struct.new(:klass, :explanation, :backtrace_message, :highlighted_source)
                       .new('RuntimeError', '', [], '')
  end

  def example_title = 'media'
  def duration = '0.00000'
  def status = 'passed'
  def klass(_prefix = 'badge-') = 'success'
  def has_spec? = false
  def has_screenshots? = true
  def has_screenrecord? = true
  def has_exception? = true
  def has_failed_screenshot? = true
end

def report_variables(examples: [])
  { title: 'Calculator', theme: 'yeti', passed: examples.size, failed: 0, pending: 0,
    examples: examples, total_group_examples: examples.size, example_status: 'success',
    status: 'passed', summary_duration: '0.00000' }
end

# The report is opened in a browser and archived as a CI artifact, so anything that comes from a
# spec description has to be escaped rather than written into the page as markup.
RSpec.describe 'report templates' do
  def render(template_name, variables)
    template = File.read(File.join(File.expand_path('../../templates', __dir__), template_name))
    formatter = RspecPrettyHtmlReporter.allocate
    variables.each { |name, value| formatter.instance_variable_set("@#{name}", value) }

    formatter.instance_eval do
      ERB.new(template).result(binding)
    end
  end

  describe 'report.erb' do
    let(:html) { render('report.erb', report_variables) }

    it 'escapes the group description' do
      html = render('report.erb', report_variables.merge(title: 'Calculator <script>alert(1)</script>'))

      expect(html).to include('Calculator &lt;script&gt;alert(1)&lt;/script&gt;')
      expect(html).not_to include('<script>alert(1)</script>')
    end

    context 'with media' do
      let(:html) { render('report.erb', report_variables(examples: [MediaExample.new])) }

      it 'escapes and quotes the screenshot paths and captions' do
        escaped_path = './screenshots/one &quot;quoted&quot; &amp; &lt;b&gt;.png'

        expect(html).to include(%(href="#{escaped_path}"))
        expect(html).to include(%(src="#{escaped_path}"))
        expect(html).to include('Caption &lt;b&gt;bold&lt;/b&gt; &amp; more')
        expect(html).not_to include('Caption <b>bold</b> & more')
      end

      it 'escapes and quotes the screenrecord path' do
        expect(html).to include('src="./screenrecords/clip &quot;one&quot; &amp; &lt;b&gt;.mp4"')
      end

      it 'escapes and quotes the failed screenshot path' do
        escaped_path = './screenshots/fail &quot;one&quot; &amp; &lt;b&gt;.png'

        expect(html).to include(%(href="#{escaped_path}"))
        expect(html).to include(%(src="#{escaped_path}"))
      end
    end
  end

  describe 'overview.erb' do
    let(:html) do
      render(
        'overview.erb',
        theme: 'yeti',
        overview: {
          'Calculator' => { group: 'Calculator <b>bold</b>', duration: '0.00000', pending: [], failed: [],
                            passed: [], klass: 'success', status: 'passed' }
        },
        total_examples: 0,
        total_duration: [0.0],
        passed: 0,
        failed: 0,
        pending: 0
      )
    end

    it 'escapes the group name in the summary table' do
      expect(html).to include('Calculator &lt;b&gt;bold&lt;/b&gt;')
      expect(html).not_to include('Calculator <b>bold</b>')
    end
  end
end
