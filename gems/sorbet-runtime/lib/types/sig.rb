# frozen_string_literal: true
# typed: strict

# Used as a mixin to any class so that you can call `sig`.
# Docs at https://sorbet.org/docs/sigs
module T::Sig
  def method_added(method_name)
    super if defined?(super)

    T::Private::Methods._on_method_added(T.unsafe(self), T.unsafe(self), method_name)
  end

  def singleton_method_added(method_name)
    super if defined?(super)

    T::Private::Methods._on_method_added(T.unsafe(self), T.unsafe(self).singleton_class, method_name)
  end

  def self.included(other)
    return unless other == Module

    other.module_eval do
      # Module#method_added is defined to be a no-op method that does not call
      # `super` and immediately returns `nil`. This means that `method_added`
      # methods defined on an ancestor of `Module` are never called, so for
      # `Module` itself, we need to redefine that method.
      #
      # We can redefine it to call `super`, which will forward it to the
      # `method_added` defined above which has already been `include`'d into
      # the hierarchy.
      #
      # (`singleton_method_added` is defined on `BasicObject`, so ours does
      # override that one.)
      def method_added(method_name) = super
    end
  end

  module WithoutRuntime
    # At runtime, does nothing, but statically it is treated exactly the same
    # as T::Sig#sig. Only use it in cases where you can't use T::Sig#sig.
    def self.sig(arg0=nil, &blk); end

    original_verbose = $VERBOSE
    $VERBOSE = false

    # At runtime, does nothing, but statically it is treated exactly the same
    # as T::Sig#sig. Only use it in cases where you can't use T::Sig#sig.
    T::Sig::WithoutRuntime.sig { params(arg0: T.nilable(Symbol), blk: T.proc.bind(T::Private::Methods::DeclBuilder).void).void }
    def self.sig(arg0=nil, &blk); end # rubocop:disable Lint/DuplicateMethods

    $VERBOSE = original_verbose
  end

  # Declares a method with type signatures and/or
  # abstract/override/... helpers. See the documentation URL on
  # {T::Helpers}
  T::Sig::WithoutRuntime.sig { params(arg0: T.nilable(Symbol), blk: T.proc.bind(T::Private::Methods::DeclBuilder).void).void }
  def sig(arg0=nil, &blk)
    T::Private::Methods.declare_sig(T.unsafe(self), Kernel.caller_locations(1, 1)&.first, arg0, &blk)
  end
end
