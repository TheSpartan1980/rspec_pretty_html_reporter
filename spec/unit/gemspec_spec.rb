# frozen_string_literal: true

require_relative 'spec_helper'
require 'fileutils'
require 'open3'
require 'rubygems/package'
require 'tmpdir'

# The gem is published from a checkout but can also be built from a tarball, where there is no .git.
# The file list therefore comes from the tree; these tests build a gem in a copy without .git and
# read the package back, which is the only way to prove what a user would download.
RSpec.describe 'the gemspec' do
  def repo_root
    File.expand_path('../..', __dir__)
  end

  # A copy of everything the gem ships, with no .git and no README or LICENSE left behind.
  def build_in_a_tree_without_git
    Dir.mktmpdir do |dir|
      %w[lib resources templates].each { |entry| FileUtils.cp_r(File.join(repo_root, entry), dir) }
      %w[README.md LICENSE.txt rspec_pretty_html_reporter.gemspec].each do |entry|
        FileUtils.cp(File.join(repo_root, entry), dir)
      end
      yield dir
    end
  end

  def build_gem(dir)
    output, error, status = Open3.capture3('gem', 'build', 'rspec_pretty_html_reporter.gemspec', chdir: dir)
    expect(status).to be_success, "#{output}\n#{error}"

    gem_file = Dir[File.join(dir, '*.gem')].first
    expect(gem_file).not_to be_nil, 'gem build produced no package'

    Gem::Package.new(gem_file).spec.files
  end

  it 'ships the runtime files when built from a tree without .git' do
    build_in_a_tree_without_git do |dir|
      expect(File).not_to exist(File.join(dir, '.git'))

      files = build_gem(dir)

      expect(files).to include(
        'lib/rspec_pretty_html_reporter.rb',
        'lib/rspec_pretty_html_reporter/helpers.rb',
        'templates/report.erb',
        'templates/overview.erb',
        'resources/bootstrap-4.0.0-dist/css/bootstrap.min.css',
        'resources/js/chart-3.7.1.js',
        'README.md',
        'LICENSE.txt'
      )
      expect(files).to all(satisfy { |file| !file.end_with?('/') })
    end
  end

  it 'ships a file that is not committed to git' do
    build_in_a_tree_without_git do |dir|
      File.write(File.join(dir, 'resources', 'uncommitted.txt'), 'built from a tarball')

      expect(build_gem(dir)).to include('resources/uncommitted.txt')
    end
  end
end
