"""Create a 300x300 JPEG thumbnail for each image uploaded to S3.

Set OUTPUT_BUCKET to a bucket different from the source bucket to avoid
reprocessing output objects. Package Pillow with the Lambda deployment.
"""

import io
import logging
import os
from urllib.parse import unquote_plus

import boto3
from PIL import Image, ImageOps

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")
THUMBNAIL_SIZE = (300, 300)


def lambda_handler(event, context):
    output_bucket = os.environ.get("OUTPUT_BUCKET")
    if not output_bucket:
        raise RuntimeError("OUTPUT_BUCKET environment variable must be set")

    records = event.get("Records")
    if not isinstance(records, list) or not records:
        raise ValueError("Event must contain at least one S3 record")

    processed = []
    for record in records:
        source_bucket = record["s3"]["bucket"]["name"]
        source_key = unquote_plus(record["s3"]["object"]["key"])

        if source_bucket == output_bucket:
            raise ValueError("OUTPUT_BUCKET must differ from the source bucket")

        response = s3.get_object(Bucket=source_bucket, Key=source_key)
        with response["Body"] as image_file:
            with Image.open(image_file) as source_image:
                image = ImageOps.exif_transpose(source_image)
                image.thumbnail(THUMBNAIL_SIZE, Image.Resampling.LANCZOS)

                if "A" in image.getbands() or "transparency" in image.info:
                    rgba_image = image.convert("RGBA")
                    thumbnail = Image.new("RGB", rgba_image.size, "white")
                    thumbnail.paste(rgba_image, mask=rgba_image.getchannel("A"))
                else:
                    thumbnail = image.convert("RGB")

                output = io.BytesIO()
                thumbnail.save(output, format="JPEG", quality=85, optimize=True)

        output_key = f"processed/{source_key}.jpg"
        s3.put_object(
            Bucket=output_bucket,
            Key=output_key,
            Body=output.getvalue(),
            ContentType="image/jpeg",
        )
        logger.info(
            "Created thumbnail s3://%s/%s from s3://%s/%s",
            output_bucket,
            output_key,
            source_bucket,
            source_key,
        )
        processed.append({"bucket": output_bucket, "key": output_key})

    return {"processed": processed}
