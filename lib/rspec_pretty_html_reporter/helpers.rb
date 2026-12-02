# frozen_string_literal: true

module Helpers

  ##
  # Appends a number to duplicate filename to avoid them being overwritten
  # by Specs with the same description.
  #
  # Renames duplicate filenames for specs that have the same description
  # @param [String] filename  Duplicate filename to rename
  # @return [String]          Renamed filename
  ##
  def self.rename_duplicate_filename(filename)
    if File.exist?(filename)
      base, ext = /\A(.+?)(\.[^.]+)?\Z/.match(filename).to_a[1..]
      number = 2
      number += 1 while File.exist?(filename = "#{base}-#{number}#{ext}")
    end
    filename
  end

  ##
  # Allows the theme to be changed in the report template
  # @param [String] name  The name of the theme to be used with the report
  # @return [String]      The lowercase name of the chosen theme, defaults to the yeti theme if the ENV['THEME']
  # variable is not specified when running the tests
  ##
  def self.theme(name)
    name = name.downcase unless name.nil?
    case name
    when 'cerulean', 'litera', 'materia', 'sketchy', 'spacelab'
      name
    else
      'yeti'
    end
  end

  ##
  # Checks a report path before the report directory is emptied. The report directory is removed
  # with FileUtils.rm_rf, so a REPORT_PATH that points at the root, the home directory or any
  # directory that contains the working directory has to stop the run instead of being followed.
  # Symlinks are resolved first, so a symlink to one of those directories is refused too.
  # @param [String, nil] path  The configured report path
  # @return [String]           The path, expanded
  # @raise [ArgumentError]     When the path is empty or resolves to a protected directory
  ##
  def self.validate_report_path!(path)
    raise ArgumentError, 'REPORT_PATH is empty; refusing to use it as the report directory' if path.nil? || path.strip.empty?

    expanded = File.expand_path(path)
    resolved = resolved_path(expanded)
    protected_paths = {
      'the filesystem root' => File.expand_path('/'),
      'the home directory' => Dir.home,
      'the working directory' => Dir.pwd
    }
    reason = protected_paths.find { |_reason, dir| resolved == resolved_path(File.expand_path(dir)) }&.first

    if reason.nil? && working_directory_inside?(resolved)
      reason = 'a directory that contains the working directory'
    end

    if reason
      raise ArgumentError, "REPORT_PATH #{path.inspect} is #{reason}; refusing to delete it for the report"
    end

    expanded
  end

  ##
  # Resolves symlinks when the path exists, so the protected-directory check cannot be bypassed
  # with a link. A path that does not exist has nothing to resolve.
  # @param [String] path  The path to resolve
  # @return [String]      The path with symlinks resolved where possible
  ##
  def self.resolved_path(path)
    File.exist?(path) ? File.realpath(path) : path
  rescue SystemCallError
    path
  end

  ##
  # @param [String] path  The resolved report path
  # @return [Boolean]     True when deleting the path would also delete the working directory
  ##
  def self.working_directory_inside?(path)
    working_directory = resolved_path(File.expand_path(Dir.pwd))
    working_directory.start_with?("#{path.chomp('/')}/")
  end
end
