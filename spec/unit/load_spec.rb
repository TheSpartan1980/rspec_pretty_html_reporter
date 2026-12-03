# frozen_string_literal: true

require_relative 'spec_helper'
require 'open3'
require 'rbconfig'

RSpec.describe 'loading the reporter' do
  def lib_dir
    File.expand_path('../../lib', __dir__)
  end

  def without_bundler(&block)
    defined?(Bundler) ? Bundler.with_unbundled_env(&block) : yield
  end

  # Spawn a Ruby that has the gems on its load path but never ran `bundler/setup`, which is the
  # condition the reporter used to crash on. The paths are captured while the bundle is active and
  # then re-supplied as RUBYLIB: stripping the Bundler environment alone would also strip the paths
  # to gems that live in vendor/bundle (CI), and keeping it lets RubyGems auto-require
  # bundler/setup whenever BUNDLE_GEMFILE is set.
  def load_in_a_plain_ruby(script)
    gem_paths = $LOAD_PATH.join(File::PATH_SEPARATOR)

    without_bundler do
      Open3.capture2e({ 'RUBYLIB' => gem_paths }, RbConfig.ruby, '-I', lib_dir, '-e', script)
    end
  end

  it 'loads and resolves a report path with no Bundler loaded' do
    script = <<~RUBY
      abort 'Bundler was loaded' if defined?(Bundler)
      require 'rspec_pretty_html_reporter'
      puts RspecPrettyHtmlReporter::DEFAULT_REPORT_PATH
    RUBY

    output, status = load_in_a_plain_ruby(script)

    expect(status).to be_success, output
    expect(output).to include(File.join(Dir.pwd, 'reports'))
  end

  it 'keeps its helper classes out of the top-level namespace' do
    script = <<~RUBY
      require 'rspec_pretty_html_reporter'
      %i[Example Oopsy].each do |name|
        abort "\#{name} is defined at the top level" if Object.const_defined?(name)
        abort "\#{name} is not namespaced under the reporter" unless RspecPrettyHtmlReporter.const_defined?(name)
      end
    RUBY

    output, status = load_in_a_plain_ruby(script)

    expect(status).to be_success, output
  end
end
