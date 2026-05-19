resource "aws_kms_key" "sns" {
  description             = "KMS key for SNS encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow SNS Service"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "daas-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type       = "metric"
        x          = 0
        y          = 0
        width      = 8
        height     = 6
        properties = {
          title   = "ALB Request Count"
          region  = "us-east-1"
          metrics = [["AWS/ApplicationELB", "RequestCount"]]
          period  = 300
          stat    = "Sum"
          view    = "timeSeries"
        }
      },
      {
        type       = "metric"
        x          = 8
        y          = 0
        width      = 8
        height     = 6
        properties = {
          title   = "ASG CPU Utilization"
          region  = "us-east-1"
          metrics = [["AWS/EC2", "CPUUtilization"]]
          period  = 300
          stat    = "Average"
          view    = "timeSeries"
        }
      },
      {
        type       = "metric"
        x          = 16
        y          = 0
        width      = 8
        height     = 6
        properties = {
          title   = "RDS CPU Utilization"
          region  = "us-east-1"
          metrics = [["AWS/RDS", "CPUUtilization"]]
          period  = 300
          stat    = "Average"
          view    = "timeSeries"
        }
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "daas-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "CPU utilization above 80%"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  actions_enabled     = true
}

resource "aws_sns_topic" "alerts" {
  name              = "daas-alerts"
  kms_master_key_id = aws_kms_key.sns.id
}
