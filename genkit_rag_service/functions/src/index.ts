// Import the Genkit core libraries and plugins.
import {GenerateResponse, genkit, Part, z} from "genkit";
import {googleAI} from "@genkit-ai/google-genai";


import { onCallGenkit } from "firebase-functions/https";

// PROD only
import { defineSecret } from "firebase-functions/params";
const apiKey = defineSecret("GOOGLE_GENAI_API_KEY");



// DEV only
// import dotenv from 'dotenv'
// import * as path from "node:path";
// dotenv.config({
//   path: path.resolve(__dirname, '../../.env')
// });
// const apiKey =process.env.GEMINI_API_KEY || '';


import {enableFirebaseTelemetry} from "@genkit-ai/firebase";
enableFirebaseTelemetry();

const ai = genkit({
    plugins: [
        googleAI({
        }),
    ],
    model:googleAI.model('gemini-2.5-flash-image')
});

const inputSchema = z.object({
    userImage: z.string().describe('Image in base64 format to be modified'),
});

const outputSchema = z.object({
    output: z.string().describe('Image in base64 format'),
});


const imageGenerationFlow = ai.defineFlow({
    name: 'imageGenerationFlow',
    inputSchema: inputSchema,
    outputSchema: outputSchema,
    }, async (input, { sendChunk }) => {

    const systemPrompt = `Act as Helpful Assistant that create creative and engaging images from images provided by user`;

    const imagePrompt = `

 Convert the first photo into an epic 3D anime-style action scene. The person is jumping outside of building from a building window, breaking through a sheet of glass mid-air , dramatic dynamic pose, hair and clothes trailing in the motion. 
    Use a rich Blue-Green color palette throughout the entire image. The environment is a dimly lit building view , no neon lights, just ambient warm lighting casting bright reflections. 
    Behind the person is a glass windows of building from where person is jumping,these windows showing a reflection of city-skyscraper that are infront of person,  reflection is showing a  skyline glowing softly in blue and teal hues. The broken glass shards float around them, mirror-like reflections of the figure visible in the shards. 
    Render in ultra-high-definition, DSLR-style photo realistic artwork with strong depth, lens-flare, subtle motion blur on the glass shards, and crisp focus on the face and action pose. Emphasize glassy reflection effects in the shards and correct lighting so the figure stands out sharply from the background. 

    Change cloth and looks of person to look cool,

    [Use user image as reference for face / body shape / outfit].
 
    
    `;

    const prompt: Part[] = [
        {
            media: { url: `data:image/png;base64,${input.userImage}` },
        },
        {
            text: imagePrompt,
        },
    ];



    const output: GenerateResponse = await ai.generate({
        prompt: prompt, system: systemPrompt
    })

    const generatedImage = output.media?.url || output.text || '';



    return {"output":generatedImage};
    }
);

export const imageGeneration = onCallGenkit({

    secrets: [apiKey],
}, imageGenerationFlow);
