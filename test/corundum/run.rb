# frozen_string_literal: true

# The unit tests on Corundum, which compiles Ruby to the BEAM: every file is
# compiled before anything runs, so they're required by name. The integration
# tests make a Rails application, which needs Rails' own test tooling.
#
#   corundum --compile -I test/corundum -I lib -I test -I <rails>/activesupport/lib \
#     -I <rails>/activemodel/lib -I <rails>/activerecord/lib test/corundum/run.rb
require_relative "../adapters_test"
require_relative "../associations_test"
require_relative "../fixtures_test"
require_relative "../model_test"
require_relative "../query_test"
require_relative "../rich_text_test"
require_relative "../validations_test"

exit(1) if Minitest.run.positive?
