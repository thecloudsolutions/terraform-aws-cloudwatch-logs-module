module "cloudwatch_logs" {
  source = "git::https://github.com/thecloudsolutions/terraform-aws-cloudwatch-logs-component.git?ref=main"

  cloudwatch_logs_map = { for key, cloudwatch_logs in var.cloudwatch_logs_map :
    key =>
    merge(cloudwatch_logs,
      {
        destinations = { for destination_key, destination in cloudwatch_logs.destinations :
          destination_key => merge(destination,
            { role_arn = try(destination.role_arn, null) != null ? destination.role_arn : try(destination.role_custom_name, null) != null ? module.iam.iam_role_arns[destination.role_custom_name] : null }
          )
        }

        subscription_filters = [for subscription_filter in cloudwatch_logs.subscription_filters :
          merge(subscription_filter,
            { role_arn = try(subscription_filter.role_arn, null) != null ? subscription_filter.role_arn : try(subscription_filter.role_custom_name, null) != null ? module.iam.iam_role_arns[subscription_filter.role_custom_name] : null }
          )
        ]

        anomaly_detectors = { for detector_key, anomaly_detector in cloudwatch_logs.anomaly_detectors :
          detector_key => merge(anomaly_detector,
            { kms_key_id = try(anomaly_detector.kms_key_id, null) != null ? anomaly_detector.kms_key_id : try(anomaly_detector.replica_key_custom_name, null) != null ? try(module.kms.kms_replica_external_key_arns[anomaly_detector.kms_key_custom_name][anomaly_detector.replica_key_custom_name], module.kms.kms_replica_key_arns[anomaly_detector.kms_key_custom_name][anomaly_detector.replica_key_custom_name]) : try(anomaly_detector.kms_key_custom_name, null) != null ? module.kms.kms_key_arns[anomaly_detector.kms_key_custom_name] : null }
          )
        }

        log_group = try(cloudwatch_logs.log_group, null) != null ? merge(cloudwatch_logs.log_group,
          { kms_key_id = try(cloudwatch_logs.log_group.kms_key_id, null) != null ? cloudwatch_logs.log_group.kms_key_id : try(cloudwatch_logs.log_group.replica_key_custom_name, null) != null ? try(module.kms.kms_replica_external_key_arns[cloudwatch_logs.log_group.kms_key_custom_name][cloudwatch_logs.log_group.replica_key_custom_name], module.kms.kms_replica_key_arns[cloudwatch_logs.log_group.kms_key_custom_name][cloudwatch_logs.log_group.replica_key_custom_name]) : try(cloudwatch_logs.log_group.kms_key_custom_name, null) != null ? module.kms.kms_key_arns[cloudwatch_logs.log_group.kms_key_custom_name] : null }
        ) : null
      }
    )
  }

  depends_on = [module.kms, module.iam]
}

module "kms" {
  source = "git::https://github.com/thecloudsolutions/terraform-aws-kms-component.git?ref=main"

  kms_map = { for key, kms in var.kms_map :
    key => merge(kms,
      {
        key = try(kms.key, null) != null ? merge(kms.key,
          { policy = try(kms.key.policy, null) != null ? kms.key.policy : try(kms.key.policy_custom_name, null) != null ? module.iam.iam_policy_document_jsons[kms.key.iam_custom_name][kms.key.policy_custom_name] : null }
        ) : null

        external_key = try(kms.external_key, null) != null ? merge(kms.external_key,
          { policy = try(kms.external_key.policy, null) != null ? kms.external_key.policy : try(kms.external_key.policy_custom_name, null) != null ? module.iam.iam_policy_document_jsons[kms.external_key.iam_custom_name][kms.external_key.policy_custom_name] : null }
        ) : null

        grants = { for grant_key, grant in kms.grants :
          grant_key => merge(grant,
            {
              grantee_principal  = try(grant.grantee_principal, null) != null ? grant.grantee_principal : try(grant.grantee_role_custom_name, null) != null ? module.iam.iam_role_arns[grant.grantee_role_custom_name] : try(grant.grantee_user_custom_name, null) != null ? module.iam.iam_user_arns[grant.grantee_iam_custom_name][grant.grantee_user_custom_name] : try(grant.grantee_service_linked_role_custom_name, null) != null ? module.iam.iam_service_linked_role_arns[grant.grantee_iam_custom_name][grant.grantee_service_linked_role_custom_name] : null
              retiring_principal = try(grant.retiring_principal, null) != null ? grant.retiring_principal : try(grant.retiring_role_custom_name, null) != null ? module.iam.iam_role_arns[grant.retiring_role_custom_name] : try(grant.retiring_user_custom_name, null) != null ? module.iam.iam_user_arns[grant.retiring_iam_custom_name][grant.retiring_user_custom_name] : try(grant.retiring_service_linked_role_custom_name, null) != null ? module.iam.iam_service_linked_role_arns[grant.retiring_iam_custom_name][grant.retiring_service_linked_role_custom_name] : null
            }
          )
        }

        replica_keys = { for replica_key, replica in kms.replica_keys :
          replica_key => merge(replica,
            { policy = try(replica.policy, null) != null ? replica.policy : try(replica.policy_custom_name, null) != null ? module.iam.iam_policy_document_jsons[replica.iam_custom_name][replica.policy_custom_name] : null }
          )
        }

        replica_external_keys = { for replica_key, replica in kms.replica_external_keys :
          replica_key => merge(replica,
            { policy = try(replica.policy, null) != null ? replica.policy : try(replica.policy_custom_name, null) != null ? module.iam.iam_policy_document_jsons[replica.iam_custom_name][replica.policy_custom_name] : null }
          )
        }

        key_policy = try(kms.key_policy, null) != null ? merge(kms.key_policy,
          { policy = try(kms.key_policy.policy, null) != null ? kms.key_policy.policy : try(kms.key_policy.policy_custom_name, null) != null ? module.iam.iam_policy_document_jsons[kms.key_policy.iam_custom_name][kms.key_policy.policy_custom_name] : null }
        ) : null
      }
    )
  }
}

module "iam" {
  source = "git::https://github.com/thecloudsolutions/terraform-aws-iam-component.git?ref=main"

  iam_map = var.iam_map
}
