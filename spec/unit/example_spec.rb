# frozen_string_literal: true

require_relative 'spec_helper'
require 'tmpdir'

RSpec.describe RspecPrettyHtmlReporter::Example do
  def build_example(description: 'adds numbers', status: :passed, run_time: 0.123456, metadata: {})
    execution_result = double('execution_result', run_time: run_time, status: status)
    double(
      'example',
      example_group: 'Calculator',
      description: description,
      full_description: "Calculator #{description}",
      execution_result: execution_result,
      metadata: { file_path: 'spec/calculator_spec.rb' }.merge(metadata),
      exception: nil
    )
  end

  subject(:example) { described_class.new(build_example) }

  describe '#example_title' do
    it 'joins the group name and the description' do
      expect(example.example_title).to eq('Calculator → adds numbers')
    end

    it 'drops the RSpec ExampleGroups wrapper' do
      rspec_example = build_example
      allow(rspec_example).to receive(:example_group).and_return('RSpec::ExampleGroups::Calculator')

      expect(described_class.new(rspec_example).example_title).to eq('Calculator → adds numbers')
    end
  end

  describe '#run_time' do
    it 'rounds the execution time to five decimal places' do
      expect(example.run_time).to eq(0.12346)
    end
  end

  describe '#duration' do
    it 'formats the execution time for the report' do
      expect(example.duration).to eq('0.12346')
    end
  end

  describe '#klass' do
    it 'maps the status to a badge class' do
      expect(example.klass).to eq('badge-success')
    end

    it 'accepts a different prefix' do
      expect(example.klass('bg-')).to eq('bg-success')
    end
  end

  describe 'the has_* predicates' do
    it 'reports no exception, spec, screenshots or screenrecord by default' do
      expect(example.has_exception?).to be(false)
      expect(example.has_spec?).to be(false)
      expect(example.has_screenshots?).to be(false)
      expect(example.has_screenrecord?).to be(false)
      expect(example.has_failed_screenshot?).to be(false)
    end

    it 'reports the screenshots and screenrecord that are in the metadata' do
      with_media = described_class.new(
        build_example(metadata: { screenshots: ['a.png'], screenrecord: 'a.mp4', failed_screenshot: 'b.png' })
      )

      expect(with_media.has_screenshots?).to be(true)
      expect(with_media.has_screenrecord?).to be(true)
      expect(with_media.has_failed_screenshot?).to be(true)
    end
  end

  describe '#set_spec' do
    it 'highlights the spec as Gherkin and strips the comment marker' do
      example.set_spec("#-> Feature: Addition\n#->   Scenario: two numbers\n")

      expect(example.has_spec?).to be(true)
      expect(example.spec).to include('class="highlight"')
      expect(example.spec).not_to include('#->')
      expect(plain_text(example.spec)).to include('Feature: Addition')
      expect(plain_text(example.spec)).to include('Scenario: two numbers')
    end
  end

  describe '.load_spec_comments!' do
    around do |example|
      Dir.mktmpdir { |dir| @dir = dir; example.run }
    end

    def spec_example(path, line_number)
      double('example', file_path: path, metadata: { line_number: line_number }, set_spec: nil)
    end

    it 'reads the comment lines that follow the example' do
      path = File.join(@dir, 'spec.rb')
      File.write(path, "it 'one' do\n  #-> Given a thing\nend\n")
      captured = nil
      example = double('example', file_path: path, metadata: { line_number: 1 })
      allow(example).to receive(:set_spec) { |text| captured = text }

      described_class.load_spec_comments!([example])

      expect(captured).to include('Given a thing')
    end

    it 'skips a file that has been deleted' do
      example = spec_example(File.join(@dir, 'gone_spec.rb'), 1)

      expect { described_class.load_spec_comments!([example]) }.not_to raise_error
    end

    it 'skips a missing file path' do
      expect { described_class.load_spec_comments!([spec_example(nil, 1)]) }.not_to raise_error
    end

    it 'skips a line number past the end of the file' do
      path = File.join(@dir, 'short_spec.rb')
      File.write(path, "it 'works' do\nend\n")

      expect { described_class.load_spec_comments!([spec_example(path, 999)]) }.not_to raise_error
    end
  end
end
