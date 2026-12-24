# frozen_string_literal: true

# A stand-in for Minitest on Corundum, which can't compile Minitest itself yet
# (it goes by threads, mutexes and at_exit). It has the assertions these tests
# use, and runs every test_* method, in order: see run.rb.
module Minitest
  class Assertion < StandardError; end
  class Skip < Assertion; end

  class Test
    def setup = nil
    def teardown = nil
    def before_setup = nil

    def assert(ok, msg = nil)
      raise Assertion, (msg || "Expected #{ok.inspect} to be truthy.") unless ok
    end

    def refute(ok, msg = nil) = assert(!ok, msg || "Expected #{ok.inspect} to not be truthy.")
    def assert_equal(a, b, msg = nil) = assert(a == b, "#{msg}\nExpected: #{a.inspect}\n  Actual: #{b.inspect}")
    def refute_equal(a, b, msg = nil) = assert(a != b, "Expected #{a.inspect} to not be equal to #{b.inspect}.")
    def assert_nil(a, msg = nil) = assert(a.nil?, "Expected #{a.inspect} to be nil.")
    def refute_nil(a, msg = nil) = assert(!a.nil?, "Expected nil to not be nil.")
    def assert_empty(a, msg = nil) = assert(a.empty?, "Expected #{a.inspect} to be empty.")
    def refute_empty(a, msg = nil) = assert(!a.empty?, "Expected #{a.inspect} to not be empty.")
    def assert_includes(a, x, msg = nil) = assert(a.include?(x), "Expected #{a.inspect} to include #{x.inspect}.")
    def refute_includes(a, x, msg = nil) = assert(!a.include?(x), "Expected #{a.inspect} to not include #{x.inspect}.")
    def assert_match(r, s, msg = nil) = assert(r.match?(s), "Expected #{r.inspect} to match #{s.inspect}.")
    def refute_match(r, s, msg = nil) = assert(!r.match?(s), "Expected #{r.inspect} to not match #{s.inspect}.")
    def assert_instance_of(c, x, msg = nil) = assert(x.instance_of?(c), "Expected #{x.inspect} to be an instance of #{c}, not #{x.class}.")
    def assert_kind_of(c, x, msg = nil) = assert(x.is_a?(c), "Expected #{x.inspect} to be a kind of #{c}, not #{x.class}.")
    def assert_respond_to(x, m, msg = nil) = assert(x.respond_to?(m), "Expected #{x.inspect} to respond to ##{m}.")
    def refute_respond_to(x, m, msg = nil) = assert(!x.respond_to?(m), "Expected #{x.inspect} to not respond to ##{m}.")
    def assert_operator(a, op, b, msg = nil) = assert(a.public_send(op, b), "Expected #{a.inspect} to be #{op} #{b.inspect}.")
    def skip(msg = "Skipped") = raise(Skip, msg)

    def assert_raises(*classes)
      classes = [StandardError] if classes.empty?
      begin
        yield
      rescue *classes => e
        return e
      end
      raise Assertion, "#{classes.inspect} expected but nothing was raised."
    end
  end

  class << self
    # -> how many failed
    def run
      ran = failed = skipped = 0
      Test.descendants.sort_by(&:name).each do |c|
        c.public_instance_methods.map(&:to_s).grep(/\Atest_/).sort.each do |m|
          ran += 1
          begin
            t = c.new
            begin
              t.before_setup
              t.setup
              t.send(m)
            ensure
              t.teardown
            end
            puts "ok #{c}##{m}"
          rescue Skip => e
            skipped += 1
            puts "skip #{c}##{m}: #{e.message}"
          rescue StandardError, ScriptError => e
            failed += 1
            puts "FAIL #{c}##{m}: #{e.class}: #{e.message}"
          end
        end
      end
      puts "#{ran} runs, #{failed} failures, #{skipped} skips"
      failed
    end
  end
end
