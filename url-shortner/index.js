const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, GetCommand, PutCommand, UpdateCommand } = require('@aws-sdk/lib-dynamodb');
const { randomUUID } = require('crypto');

const dynamo = DynamoDBDocumentClient.from(new DynamoDBClient({}));
const TABLE_NAME = process.env.DYNAMODB_TABLE_NAME;

if (!TABLE_NAME) {
  throw new Error('DYNAMODB_TABLE_NAME environment variable is required');
}

function generateShortCode() {
  // simple base36 slug of a UUID (many collisions possible in prod, use a stronger strategy)
  const raw = randomUUID().replace(/-/g, '');
  return raw.slice(0, 8);
}

async function getLongUrl(key, userId) {
  const result = await dynamo.send(new GetCommand({
    TableName: TABLE_NAME,
    Key: { short_hash: key }
  }));

  if (!result.Item) return null;
  if (result.Item.user_id !== userId) return null;

  return result.Item;
}

async function saveUrlMapping(shortCode, originalUrl, userId) {
  const now = new Date().toISOString();

  await dynamo.send(new PutCommand({
    TableName: TABLE_NAME,
    Item: {
      short_hash: shortCode,
      original_url: originalUrl,
      created_at: now,
      hits: 0,
      user_id: userId
    },
    ConditionExpression: 'attribute_not_exists(short_hash)'
  }));

  return {
    short_hash: shortCode,
    original_url: originalUrl,
    created_at: now,
    hits: 0,
    user_id: userId
  };
}

async function incrementHits(shortCode) {
  await dynamo.send(new UpdateCommand({
    TableName: TABLE_NAME,
    Key: { short_hash: shortCode },
    UpdateExpression: 'SET hits = if_not_exists(hits, :zero) + :inc',
    ExpressionAttributeValues: {
      ':inc': 1,
      ':zero': 0
    },
    ReturnValues: 'NONE'
  }));
}

exports.handler = async (event) => {
  const method = event.httpMethod;
  const path = event.path || '/';

  const userId = event.requestContext?.authorizer?.jwt?.claims?.sub || event.requestContext?.authorizer?.claims?.sub || null;

  if (!userId) {
    return { statusCode: 401, body: JSON.stringify({ error: 'Unauthorized: missing user identity' }) };
  }

  if (method === 'POST' && path === '/shorten') {
    let payload;
    try {
      payload = event.body ? JSON.parse(event.body) : {};
    } catch (e) {
      return { statusCode: 400, body: JSON.stringify({ error: 'Invalid JSON body' }) };
    }

    const url = payload.url;
    if (!url || typeof url !== 'string') {
      return { statusCode: 400, body: JSON.stringify({ error: 'url is required in body' }) };
    }

    const shortCode = generateShortCode();
    await saveUrlMapping(shortCode, url, userId);

    return {
      statusCode: 201,
      body: JSON.stringify({
        short_url: `${process.env.BASE_URL || 'https://example.com'}/${shortCode}`,
        short_code: shortCode,
        original_url: url
      })
    };
  }

  if (method === 'GET' && path.length > 1) {
    const shortCode = path.replace(/^\//, '');
    const record = await getLongUrl(shortCode, userId);

    if (!record) {
      return { statusCode: 404, body: JSON.stringify({ error: 'Short URL not found or unauthorized' }) };
    }

    await incrementHits(shortCode);

    return {
      statusCode: 302,
      headers: { Location: record.original_url },
      body: ''
    };
  }

  return { statusCode: 404, body: JSON.stringify({ error: 'Not found' }) };
};
