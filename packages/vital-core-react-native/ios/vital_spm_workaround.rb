# Workaround for https://github.com/react/react-native/issues/60503
#
# Since React Native 0.87 (react/react-native#57602), a static library pod that uses `spm_dependency`
# is built into the shared products directory (`CONFIGURATION_BUILD_DIR = ${PODS_CONFIGURATION_BUILD_DIR}`),
# so its module map is emitted as `<Module>.modulemap` rather than `<Pod>/<Module>.modulemap`.
#
# React Native only rewrites the app (aggregate) xcconfigs to the new path, and before 0.89 it rewrites
# them with the pod name rather than the module name (react/react-native#59182). Pods that depend on
# vital-core-react-native (vital-health-react-native, vital-devices-react-native) keep referencing
# `${PODS_CONFIGURATION_BUILD_DIR}/vital-core-react-native/vital_core_react_native.modulemap`, and the
# build fails with "module map file ... not found".
#
# Like the proposed upstream fix (react/react-native#60551), this keeps the Swift package products in
# the shared products directory, but copies the pod's module map, umbrella header and Swift
# compatibility header back into its per-pod directory, where CocoaPods expects them. It also reverts
# React Native's rewrite of the app xcconfigs so that every consumer uses the per-pod path.
#
# This is a no-op on React Native versions that do not build these pods into the shared products directory
# (< 0.87, or with dynamic frameworks), and once React Native stops doing so.
module VitalReactNativeSPMWorkaround
  POD_NAMES = ["vital-core-react-native"].freeze
  COMPATIBILITY_HEADER_PHASE = "Copy generated compatibility header"
  SHARED_PRODUCTS_DIR = "${PODS_CONFIGURATION_BUILD_DIR}"

  def apply_on_post_install(installer)
    super
    VitalReactNativeSPMWorkaround.keep_module_maps_in_pod_dir(installer)
  end

  def self.keep_module_maps_in_pod_dir(installer)
    project = installer.pods_project

    installer.pod_targets.select { |pod_target| POD_NAMES.include?(pod_target.label) }.each do |pod_target|
      target = project.targets.find { |t| t.name == pod_target.label }
      next if target.nil? || !built_into_shared_products_dir?(target)

      phase = target.shell_script_build_phases.find { |p| p.name.to_s.include?(COMPATIBILITY_HEADER_PHASE) }
      next if phase.nil?

      ::Pod::UI.puts "[Vital] Keeping the module map of #{pod_target.label} in its pod directory " \
        "(https://github.com/react/react-native/issues/60503)"

      pod_dir = "#{SHARED_PRODUCTS_DIR}/${TARGET_NAME}"
      phase.shell_script = phase.shell_script.gsub("${BUILT_PRODUCTS_DIR}", pod_dir)
      phase.output_paths = phase.output_paths.map { |path| path.gsub("${BUILT_PRODUCTS_DIR}", pod_dir) }

      module_name = pod_target.product_module_name
      flat_path = "#{SHARED_PRODUCTS_DIR}/#{module_name}.modulemap"
      pod_path = "#{SHARED_PRODUCTS_DIR}/#{pod_target.label}/#{module_name}.modulemap"
      revert_aggregate_modulemap_references(installer, flat_path, pod_path)
    end
  end

  def self.built_into_shared_products_dir?(target)
    target.product_type == "com.apple.product-type.library.static" &&
      target.build_configurations.any? { |c| c.build_settings["CONFIGURATION_BUILD_DIR"] == SHARED_PRODUCTS_DIR }
  end

  # React Native re-saves these in-memory Config objects later in post_install, so mutate them in place.
  def self.revert_aggregate_modulemap_references(installer, flat_path, pod_path)
    installer.aggregate_targets.each do |aggregate_target|
      aggregate_target.xcconfigs.each do |config_name, config_file|
        changed = false
        %w[OTHER_CFLAGS OTHER_SWIFT_FLAGS].each do |key|
          value = config_file.attributes[key]
          next if value.nil? || !value.include?(flat_path)

          config_file.attributes[key] = value.gsub(flat_path, pod_path)
          changed = true
        end
        config_file.save_as(aggregate_target.xcconfig_path(config_name)) if changed
      end
    end
  end
end

if defined?(::SPMManager) && !::SPMManager.ancestors.include?(VitalReactNativeSPMWorkaround)
  ::SPMManager.prepend(VitalReactNativeSPMWorkaround)
end
