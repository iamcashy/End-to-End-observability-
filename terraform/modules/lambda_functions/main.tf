resource "aws_iam_role" "lambda_role" {
    name = "${var.function_name}-role"

    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
            {
                Action = "sts:AssumeRole"
                Effect = "Allow"
                Principal = {
                    Service = "lambda.amazonaws.com"
                }
            },
        ]
    })
  
}

#iam policy for lambda function 
resource "aws_iam_policy" "lambda_policy" {
    name        = "${var.function_name}-policy"
    description = "IAM policy for ${var.function_name} Lambda function"
    policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
            {   
                Effect = "Allow"
                Action = [
                    "s3:GetObject",
                    "s3:PutObject",
                    "s3:ListBucket"
                ]
        
                Resource = "${var.upload_bucket_arn}/*"
            },
            {    
                Effect = "Allow"
                Action = [
                    "logs:CreateLogGroup",
                    "logs:CreateLogStream",
                    "logs:PutLogEvents"
                ]
            
                Resource = "arn:aws:logs:${var.aws_region}:*:*"
            },
            {
                Effect = "Allow"
                Action = [
                    "s3:PutObject",
                    "s3:PutObjectAcl",

                ]
                Resource = "${var.processed_bucket_arn}/*"  
            },
            { 
              Effect = "Allow"
              Action = [
                "cloudwatch:PutMetricData"
              ]
              
              Resource = "*"



            }
        ]
    })
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
    role       = aws_iam_role.lambda_role.name
    policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_cloudwatch_log_group" "lambda_log_group" {
    name =  "/aws/lambda/${var.function_name}"
    retention_in_days = var.log_retention_days

    tags = merge(
        var.tags,
        {
            Name = "${var.function_name}-logs"
        }
    )
  
}

#lambda function
resource "aws_lambda_function" "function" {
    function_name = var.function_name
    handler       = var.handler
    runtime       = var.runtime
    timeout       = var.timeout
    memory_size   = var.lambda_memory_size
    filename      = var.lambda_zip_path
    source_code_hash = var.source_code_hash
    role          = aws_iam_role.lambda_role.arn
    layers        = [var.lambda_layers_arn]

    environment {
        variables = {
            UPLOAD_BUCKET_NAME   = var.upload_bucket_id
            PROCESSED_BUCKET_NAME = var.processed_bucket_id
            LOG_LEVEL            = var.log_level
        }
    }

    tags = merge(
        var.tags,
        {
            Name = var.function_name
        }
    )
    depends_on = [ 
        aws_cloudwatch_log_group.lambda_log_group,
        aws_iam_role_policy_attachment.lambda_policy
     ]
}