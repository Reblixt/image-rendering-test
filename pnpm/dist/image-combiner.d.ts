export interface CombineImagesOptions {
    backImagePath: string;
    skinImagePath: string;
    outputPath: string;
    width?: number;
    height?: number;
}
export declare function combineImages(options: CombineImagesOptions): Promise<void>;
export declare function combineImagesFromAssets(backImageName: string, skinImageName: string, outputName?: string, size?: number): Promise<void>;
//# sourceMappingURL=image-combiner.d.ts.map