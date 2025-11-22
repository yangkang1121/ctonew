# -*- coding: utf-8 -*-
"""
ArcPy script for SetNull processing and mosaic operations
Handles raster data with SetNull operations
"""

import arcpy
import os
import sys

# Set UTF-8 encoding for console output
if sys.version_info[0] < 3:
    # Python 2
    reload(sys)
    sys.setdefaultencoding('utf-8')

def process_rasters(workspace, output_workspace):
    """
    Process rasters with SetNull operations
    
    Args:
        workspace: Input workspace containing rasters
        output_workspace: Output workspace for processed rasters
    """
    arcpy.env.workspace = workspace
    arcpy.env.overwriteOutput = True
    
    # Get list of rasters
    raster_list = arcpy.ListRasters()
    
    if not raster_list:
        print("No rasters found in workspace")
        return
    
    print("Found %d rasters to process" % len(raster_list))
    
    # Process each raster
    processed_rasters = []
    for raster in raster_list:
        try:
            print("Processing raster: %s" % raster)
            
            # Get raster path
            raster_path = os.path.join(workspace, raster)
            
            # Create output path
            output_name = "setnull_" + raster
            output_path = os.path.join(output_workspace, output_name)
            
            # Perform SetNull operation
            # Set cells with value 0 to NoData
            arcpy.sa.SetNull(raster_path, raster_path, "VALUE = 0").save(output_path)
            
            processed_rasters.append(output_path)
            print("Successfully processed: %s" % raster)
            
        except Exception as e:
            # Fix for UnicodeDecodeError: properly handle Chinese characters in exception messages
            try:
                error_msg = unicode(e) if sys.version_info[0] < 3 else str(e)
                print(u"SetNull failed for %s: %s" % (raster, error_msg))
            except:
                # Fallback: if encoding still fails, use repr
                print("SetNull failed for %s: %r" % (raster, e))
            continue
    
    # Perform mosaic if we have processed rasters
    if len(processed_rasters) > 1:
        try:
            print("Starting mosaic operation...")
            mosaic_output = os.path.join(output_workspace, "mosaic_result.tif")
            arcpy.MosaicToNewRaster_management(
                processed_rasters,
                output_workspace,
                "mosaic_result.tif",
                pixel_type="32_BIT_FLOAT",
                number_of_bands=1
            )
            print("Mosaic completed: %s" % mosaic_output)
        except Exception as e:
            try:
                error_msg = unicode(e) if sys.version_info[0] < 3 else str(e)
                print(u"Mosaic failed: %s" % error_msg)
            except:
                print("Mosaic failed: %r" % e)
    
    print("Processing complete. Processed %d rasters." % len(processed_rasters))


def main():
    """Main function"""
    # Example usage
    workspace = r"C:\Data\Input"
    output_workspace = r"C:\Data\Output"
    
    # Check if workspaces exist
    if not os.path.exists(workspace):
        print("Input workspace does not exist: %s" % workspace)
        return
    
    if not os.path.exists(output_workspace):
        os.makedirs(output_workspace)
        print("Created output workspace: %s" % output_workspace)
    
    process_rasters(workspace, output_workspace)


if __name__ == "__main__":
    main()
