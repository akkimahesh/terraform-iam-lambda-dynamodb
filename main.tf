############################
# IAM ROLE FOR LAMBDA
############################

resource "aws_iam_role" "lambda_role" {
  name = "admin_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "dynamodb_access" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

############################
# LAMBDA FUNCTION
############################

resource "aws_lambda_function" "lambda_function" {
  function_name = "lambda_function"
  role          = aws_iam_role.lambda_role.arn

  filename         = "${path.module}/projectfunction.zip"
  source_code_hash = filebase64sha256("${path.module}/projectfunction.zip")

  handler = "lambda_function.lambda_handler"
  runtime = "python3.10"

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.basic_table.name
    }
  }
}

# ############################
# # DYNAMODB TABLE
# ############################

resource "aws_dynamodb_table" "basic_table" {
  name         = "maheshakkitable"
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "email"

  attribute {
    name = "email"
    type = "S"
  }
}

# ############################terraform destroy -target=aws_dynamodb_table.basic_table

# # API GATEWAY
# ############################

# resource "aws_api_gateway_rest_api" "api" {
#   name = "lambda-public-api"

#   endpoint_configuration {
#     types = ["REGIONAL"]
#   }
# }

# # Resource: /contact
# resource "aws_api_gateway_resource" "contact" {
#   rest_api_id = aws_api_gateway_rest_api.api.id
#   parent_id   = aws_api_gateway_rest_api.api.root_resource_id
#   path_part   = "contact"
# }

# # GET Method
# resource "aws_api_gateway_method" "get_method" {
#   rest_api_id   = aws_api_gateway_rest_api.api.id
#   resource_id   = aws_api_gateway_resource.contact.id
#   http_method   = "GET"
#   authorization = "NONE"
# }

# # POST Method
# resource "aws_api_gateway_method" "post_method" {
#   rest_api_id   = aws_api_gateway_rest_api.api.id
#   resource_id   = aws_api_gateway_resource.contact.id
#   http_method   = "POST"
#   authorization = "NONE"
# }

# # GET Integration
# resource "aws_api_gateway_integration" "get_integration" {
#   rest_api_id             = aws_api_gateway_rest_api.api.id
#   resource_id             = aws_api_gateway_resource.contact.id
#   http_method             = aws_api_gateway_method.get_method.http_method
#   integration_http_method = "POST"
#   type                    = "AWS_PROXY"
#   uri                     = aws_lambda_function.lambda_function.invoke_arn
# }

# # POST Integration
# resource "aws_api_gateway_integration" "post_integration" {
#   rest_api_id             = aws_api_gateway_rest_api.api.id
#   resource_id             = aws_api_gateway_resource.contact.id
#   http_method             = aws_api_gateway_method.post_method.http_method
#   integration_http_method = "POST"
#   type                    = "AWS_PROXY"
#   uri                     = aws_lambda_function.lambda_function.invoke_arn
# }

# ############################
# # LAMBDA PERMISSION
# ############################

# resource "aws_lambda_permission" "api_permission" {
#   statement_id  = "AllowAPIGatewayInvoke"
#   action        = "lambda:InvokeFunction"
#   function_name = aws_lambda_function.lambda_function.function_name
#   principal     = "apigateway.amazonaws.com"

#   source_arn = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
# }

# ############################
# # DEPLOYMENT
# ############################

# resource "aws_api_gateway_deployment" "deployment" {
#   depends_on = [
#     aws_api_gateway_integration.get_integration,
#     aws_api_gateway_integration.post_integration
#   ]

#   rest_api_id = aws_api_gateway_rest_api.api.id

#   triggers = {
#     redeployment = sha1(jsonencode(aws_api_gateway_rest_api.api.body))
#   }

#   lifecycle {
#     create_before_destroy = true
#   }
# }




