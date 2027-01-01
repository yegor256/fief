require 'loog'
# SPDX-FileCopyrightText: Copyright (c) 2023 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'minitest/autorun'
require 'minitest/mock'
require_relative '../lib/fief/repos'

# Test for Repos.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2023 Yegor Bugayenko
# License:: MIT
class TestRepos < Minitest::Test
  def test_simple_list
    assert_includes(Fief::Repos.new({ include: ['a/b', 'c/d'], exclude: [] }, nil, Loog::NULL).all, 'a/b')
  end

  def test_excludes_some
    refute_includes(Fief::Repos.new({ include: ['a/b', 'c/d'], exclude: ['a/*'] }, nil, Loog::NULL).all, 'a/b')
  end

  def test_overlapping_user_masks
    api = Minitest::Mock.new
    api.expect(:user, { type: 'User' }, ['sample'])
    api.expect(
      :repositories,
      [
        { full_name: 'sample/first' }, { full_name: 'sample/second' },
        { full_name: 'sample/archived', archived: true }
      ], ['sample', { type: 'public' }]
    )
    assert_equal(
      %w[sample/first sample/second],
      Fief::Repos.new({ include: %w[sample/* sample/first], exclude: [] }, api, Loog::NULL).all
    )
    api.verify
  end

  def test_overlapping_organization_masks
    api = Minitest::Mock.new
    api.expect(:user, { type: 'Organization' }, ['sample'])
    api.expect(
      :organization_repositories,
      [{ full_name: 'sample/first' }, { full_name: 'sample/second' }], ['sample', { type: 'public' }]
    )
    assert_equal(
      ['sample/first'],
      Fief::Repos.new({ include: %w[sample/first sample/*], exclude: ['SAMPLE/SECOND'] }, api, Loog::NULL).all
    )
    api.verify
  end

  def test_repeated_explicit_names
    assert_equal(
      %w[sample/first sample/second],
      Fief::Repos.new(
        { include: %w[sample/first SAMPLE/FIRST sample/first sample/second], exclude: [] }, nil, Loog::NULL
      ).all
    )
  end
end
